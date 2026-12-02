import 'package:flutter/foundation.dart';

import '../../domain/models/daily_usage.dart';
import '../../domain/models/usage_range.dart';
import '../../domain/models/usage_report.dart';
import '../../domain/repositories/usage_stats_repository.dart';
import '../../domain/usage_stats_exception.dart';

enum UsageAccessStatus { unknown, granted, denied }

class UsageController extends ChangeNotifier {
  UsageController({required this.repository, DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final UsageStatsRepository repository;
  final DateTime Function() _now;

  UsageAccessStatus _accessStatus = UsageAccessStatus.unknown;
  bool _isStarting = true;
  bool _isBusy = false;
  String? _errorMessage;
  UsageRange _selectedRange = UsageRange.today;
  UsageReport? _report;
  List<DailyUsage> _dailyTotals = const [];
  int _requestToken = 0;
  bool _disposed = false;

  UsageAccessStatus get accessStatus => _accessStatus;
  bool get isStarting => _isStarting;
  bool get isBusy => _isBusy;
  String? get errorMessage => _errorMessage;
  UsageRange get selectedRange => _selectedRange;
  UsageReport? get report => _report;
  List<DailyUsage> get dailyTotals => _dailyTotals;

  int? get averageDailyUsageMillis {
    if (_dailyTotals.isEmpty) return null;
    final total = _dailyTotals.fold<int>(
      0,
      (sum, day) => sum + day.usageMillis,
    );
    return total ~/ _dailyTotals.length;
  }

  Future<void> initialize() async {
    if (!_isStarting) return;
    await _refresh(initialLoad: true);
  }

  /// Rechecks permission and reloads data. Used by pull-to-refresh, the
  /// permission screen's retry action, and when the app returns to foreground.
  Future<void> refresh() => _refresh(initialLoad: false);

  Future<void> selectRange(UsageRange range) async {
    if (range == _selectedRange) return;

    _selectedRange = range;
    // Never show yesterday's totals under a newly selected time range.
    _report = null;
    _errorMessage = null;
    _safeNotify();
    await _refresh(initialLoad: false, keepReportWhileLoading: false);
  }

  Future<void> openUsageAccessSettings() {
    return repository.openUsageAccessSettings();
  }

  Future<void> _refresh({
    required bool initialLoad,
    bool keepReportWhileLoading = true,
  }) async {
    final token = ++_requestToken;

    if (initialLoad) {
      _isStarting = true;
    }
    _isBusy = true;
    _errorMessage = null;
    if (!keepReportWhileLoading) _report = null;
    _safeNotify();

    try {
      final hasAccess = await repository.hasUsageAccess();
      if (_isStale(token)) return;

      if (!hasAccess) {
        _accessStatus = UsageAccessStatus.denied;
        _report = null;
        _dailyTotals = const [];
        return;
      }

      _accessStatus = UsageAccessStatus.granted;
      final now = _now();
      final period = _selectedRange.periodAt(now);

      final results = await Future.wait<Object>([
        repository.getReport(start: period.start, end: period.end),
        repository.getDailyTotals(days: 7),
      ]);
      if (_isStale(token)) return;

      _report = results[0] as UsageReport;
      _dailyTotals = results[1] as List<DailyUsage>;
    } on UsageStatsException catch (error) {
      if (_isStale(token)) return;
      _errorMessage = error.message;
      if (error.permissionDenied) {
        _accessStatus = UsageAccessStatus.denied;
        _report = null;
        _dailyTotals = const [];
      }
    } catch (_) {
      if (_isStale(token)) return;
      _errorMessage =
          'Something went wrong while reading your local usage data. '
          'Please try again.';
    } finally {
      if (!_isStale(token)) {
        _isBusy = false;
        _isStarting = false;
        _safeNotify();
      }
    }
  }

  bool _isStale(int token) => _disposed || token != _requestToken;

  void _safeNotify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

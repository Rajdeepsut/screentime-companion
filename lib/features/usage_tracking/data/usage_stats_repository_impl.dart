import 'package:flutter/services.dart';

import '../domain/models/app_usage_entry.dart';
import '../domain/models/daily_usage.dart';
import '../domain/models/usage_report.dart';
import '../domain/repositories/usage_stats_repository.dart';
import '../domain/usage_stats_exception.dart';

/// Talks to the Kotlin UsageStatsManager bridge.
class UsageStatsRepositoryImpl implements UsageStatsRepository {
  UsageStatsRepositoryImpl({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel(channelName);

  static const channelName = 'com.screentimecompanion.app/usage_stats';

  final MethodChannel _channel;

  @override
  Future<bool> hasUsageAccess() {
    return _guard(() async {
      final result = await _channel.invokeMethod<bool>('hasUsageAccess');
      return result ?? false;
    });
  }

  @override
  Future<void> openUsageAccessSettings() {
    return _guard(() async {
      final opened = await _channel.invokeMethod<bool>(
        'openUsageAccessSettings',
      );

      if (opened != true) {
        throw const UsageStatsException(
          'Android Settings could not be opened automatically. Open Settings > '
          'Apps > Special app access > Usage access and choose '
          'ScreenTime Companion.',
        );
      }
    });
  }

  @override
  Future<UsageReport> getReport({
    required DateTime start,
    required DateTime end,
  }) {
    return _guard(() async {
      final raw = await _channel.invokeMethod<Object?>('getUsageReport', {
        'startMillis': start.millisecondsSinceEpoch,
        'endMillis': end.millisecondsSinceEpoch,
      });
      return _parseReport(raw);
    });
  }

  @override
  Future<List<DailyUsage>> getDailyTotals({int days = 7}) {
    return _guard(() async {
      final raw = await _channel.invokeMethod<Object?>('getDailyTotals', {
        'days': days,
      });

      if (raw is! List) {
        throw const UsageStatsException(
          'Android returned an unexpected daily usage response.',
        );
      }

      final totals = <DailyUsage>[];
      for (final item in raw) {
        if (item is! Map) continue;
        final usageMillis = _readInt(item['usageMillis']);
        final startMillis = _readInt(item['startMillis']);
        if (startMillis == null) continue;

        totals.add(
          DailyUsage(
            date: DateTime.fromMillisecondsSinceEpoch(startMillis),
            usageMillis: usageMillis ?? 0,
          ),
        );
      }

      totals.sort((a, b) => a.date.compareTo(b.date));
      return totals;
    });
  }

  UsageReport _parseReport(Object? raw) {
    if (raw is! Map) {
      throw const UsageStatsException(
        'Android returned an unexpected usage report.',
      );
    }

    final startMillis = _readInt(raw['startMillis']);
    final endMillis = _readInt(raw['endMillis']);
    final generatedAtMillis = _readInt(raw['generatedAtMillis']);

    if (startMillis == null || endMillis == null || generatedAtMillis == null) {
      throw const UsageStatsException(
        'The usage report is missing its measurement window.',
      );
    }

    final apps = <AppUsageEntry>[];
    final rawApps = raw['apps'];
    if (rawApps is List) {
      for (final item in rawApps) {
        if (item is! Map) continue;

        final packageName = item['packageName'] as String?;
        if (packageName == null || packageName.trim().isEmpty) continue;

        final usageMillis = _readInt(item['usageMillis']) ?? 0;
        if (usageMillis <= 0) continue;

        final appName = (item['appName'] as String?)?.trim();
        apps.add(
          AppUsageEntry(
            packageName: packageName,
            appName: (appName == null || appName.isEmpty)
                ? _humanizePackageName(packageName)
                : appName,
            usageMillis: usageMillis,
            isSystemApp: item['isSystemApp'] == true,
          ),
        );
      }
    }

    apps.sort((a, b) => b.usageMillis.compareTo(a.usageMillis));

    final totalUsageMillis =
        _readInt(raw['totalUsageMillis']) ??
        apps.fold<int>(0, (total, app) => total + app.usageMillis);

    return UsageReport(
      start: DateTime.fromMillisecondsSinceEpoch(startMillis),
      end: DateTime.fromMillisecondsSinceEpoch(endMillis),
      generatedAt: DateTime.fromMillisecondsSinceEpoch(generatedAtMillis),
      totalUsageMillis: totalUsageMillis,
      apps: List.unmodifiable(apps),
    );
  }

  int? _readInt(Object? value) {
    if (value is num) return value.toInt();
    return null;
  }

  String _humanizePackageName(String packageName) {
    final lastSegment = packageName.split('.').last.replaceAll('_', ' ');
    if (lastSegment.isEmpty) return packageName;
    return lastSegment[0].toUpperCase() + lastSegment.substring(1);
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on UsageStatsException {
      rethrow;
    } on PlatformException catch (error) {
      if (error.code == 'PERMISSION_DENIED') {
        throw const UsageStatsException(
          'Usage access is turned off. Allow it in Android Settings to see '
          'your screen-time data.',
          permissionDenied: true,
        );
      }

      throw UsageStatsException(
        error.message ??
            'Android could not read usage statistics right now. Please try '
                'again.',
      );
    } on MissingPluginException {
      throw const UsageStatsException(
        'Local screen-time tracking is only available in the Android app.',
      );
    }
  }
}

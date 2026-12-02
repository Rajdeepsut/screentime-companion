import 'package:screentime_companion/features/usage_tracking/domain/models/daily_usage.dart';
import 'package:screentime_companion/features/usage_tracking/domain/models/usage_report.dart';
import 'package:screentime_companion/features/usage_tracking/domain/repositories/usage_stats_repository.dart';

class FakeUsageStatsRepository implements UsageStatsRepository {
  FakeUsageStatsRepository({
    required this.hasAccess,
    required this.report,
    this.dailyTotals = const [],
  });

  bool hasAccess;
  UsageReport report;
  List<DailyUsage> dailyTotals;
  int settingsOpenCount = 0;

  @override
  Future<bool> hasUsageAccess() async => hasAccess;

  @override
  Future<void> openUsageAccessSettings() async {
    settingsOpenCount += 1;
  }

  @override
  Future<UsageReport> getReport({
    required DateTime start,
    required DateTime end,
  }) async {
    return report;
  }

  @override
  Future<List<DailyUsage>> getDailyTotals({int days = 7}) async {
    return dailyTotals;
  }
}

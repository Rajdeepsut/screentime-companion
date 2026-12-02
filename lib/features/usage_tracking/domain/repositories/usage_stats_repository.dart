import '../models/daily_usage.dart';
import '../models/usage_report.dart';

abstract interface class UsageStatsRepository {
  /// Whether the user has granted Android's special "Usage access" app-op.
  Future<bool> hasUsageAccess();

  /// Opens the system Usage access screen so the user can grant access.
  Future<void> openUsageAccessSettings();

  /// Reads aggregated app usage for the exact, local-time interval.
  Future<UsageReport> getReport({
    required DateTime start,
    required DateTime end,
  });

  /// Returns one total per local calendar day, oldest first.
  Future<List<DailyUsage>> getDailyTotals({int days = 7});
}

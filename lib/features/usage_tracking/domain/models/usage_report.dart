import 'app_usage_entry.dart';

/// A local snapshot of foreground app usage. It is intentionally described as
/// "app usage" everywhere in the UI because it is not an exact measure of the
/// physical screen remaining on.
class UsageReport {
  const UsageReport({
    required this.start,
    required this.end,
    required this.generatedAt,
    required this.totalUsageMillis,
    required this.apps,
  });

  final DateTime start;
  final DateTime end;
  final DateTime generatedAt;
  final int totalUsageMillis;
  final List<AppUsageEntry> apps;

  int get appCount => apps.length;

  AppUsageEntry? get topApp => apps.isEmpty ? null : apps.first;
}

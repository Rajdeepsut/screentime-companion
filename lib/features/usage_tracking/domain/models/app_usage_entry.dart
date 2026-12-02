class AppUsageEntry {
  const AppUsageEntry({
    required this.packageName,
    required this.appName,
    required this.usageMillis,
    required this.isSystemApp,
  });

  final String packageName;
  final String appName;
  final int usageMillis;
  final bool isSystemApp;

  double shareOfTotal(int totalUsageMillis) {
    if (totalUsageMillis <= 0) return 0;
    return (usageMillis / totalUsageMillis).clamp(0.0, 1.0);
  }
}

class UsageStatsException implements Exception {
  const UsageStatsException(this.message, {this.permissionDenied = false});

  final String message;
  final bool permissionDenied;

  @override
  String toString() => 'UsageStatsException: $message';
}

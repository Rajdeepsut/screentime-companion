class DailyUsage {
  const DailyUsage({required this.date, required this.usageMillis});

  final DateTime date;
  final int usageMillis;

  bool isSameDayAs(DateTime other) {
    final localDate = date.toLocal();
    return localDate.year == other.year &&
        localDate.month == other.month &&
        localDate.day == other.day;
  }
}

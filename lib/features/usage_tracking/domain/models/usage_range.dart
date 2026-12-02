/// The three report windows exposed in the first Android milestone.
///
/// A week means today plus the previous six local calendar days. A month means
/// the current local calendar month up to now. The exact timestamps are stored
/// on the generated report so the UI never has to guess what was measured.
enum UsageRange {
  today(label: 'Today', periodLabel: 'Today'),
  week(label: 'Week', periodLabel: 'Last 7 days'),
  month(label: 'Month', periodLabel: 'This month');

  const UsageRange({required this.label, required this.periodLabel});

  final String label;
  final String periodLabel;

  UsagePeriod periodAt(DateTime now) {
    final startOfToday = DateTime(now.year, now.month, now.day);

    return switch (this) {
      UsageRange.today => UsagePeriod(start: startOfToday, end: now),
      UsageRange.week => UsagePeriod(
        start: DateTime(now.year, now.month, now.day - 6),
        end: now,
      ),
      UsageRange.month => UsagePeriod(
        start: DateTime(now.year, now.month),
        end: now,
      ),
    };
  }
}

class UsagePeriod {
  const UsagePeriod({required this.start, required this.end});

  final DateTime start;
  final DateTime end;
}

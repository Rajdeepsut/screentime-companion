import 'package:flutter_test/flutter_test.dart';
import 'package:screentime_companion/features/usage_tracking/domain/models/usage_range.dart';

void main() {
  final now = DateTime(2026, 12, 2, 14, 30);

  group('UsageRange.periodAt', () {
    test('today starts at local midnight and ends now', () {
      final period = UsageRange.today.periodAt(now);

      expect(period.start, DateTime(2026, 12, 2));
      expect(period.end, now);
    });

    test('week includes the previous six calendars days', () {
      final period = UsageRange.week.periodAt(now);

      expect(period.start, DateTime(2026, 11, 26));
      expect(period.end, now);
    });

    test('month starts on the first day of the current month', () {
      final period = UsageRange.month.periodAt(now);

      expect(period.start, DateTime(2026, 12, 1));
      expect(period.end, now);
    });
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:screentime_companion/core/formatters/duration_formatter.dart';

void main() {
  group('formatUsageDuration', () {
    test('handles zero and negative values safely', () {
      expect(formatUsageDuration(0), '0m');
      expect(formatUsageDuration(-1000), '0m');
    });

    test('shows <1m for a short non-zero visit', () {
      expect(formatUsageDuration(30 * 1000), '<1m');
      expect(formatUsageDuration(59 * 1000), '<1m');
    });

    test('formats minutes and hours', () {
      expect(formatUsageDuration(60 * 1000), '1m');
      expect(formatUsageDuration(55 * 60 * 1000), '55m');
      expect(formatUsageDuration(60 * 60 * 1000), '1h');
      expect(formatUsageDuration(65 * 60 * 1000), '1h 5m');
      expect(formatUsageDuration((5 * 60 + 42) * 60 * 1000), '5h 42m');
    });
  });

  group('formatTotalDuration', () {
    test('does not show <1m in a total', () {
      expect(formatTotalDuration(59 * 1000), '0m');
      expect(formatTotalDuration(60 * 1000), '1m');
    });

    test('uses compact hours and minutes', () {
      expect(formatTotalDuration((2 * 60) * 60 * 1000), '2h');
      expect(formatTotalDuration((2 * 60 + 9) * 60 * 1000), '2h 9m');
    });
  });

  test('formatCompactDuration is suitable for tight labels', () {
    expect(formatCompactDuration(0), '0m');
    expect(formatCompactDuration(20 * 1000), '<1m');
    expect(formatCompactDuration(42 * 60 * 1000), '42m');
    expect(formatCompactDuration(80 * 60 * 1000), '1h 20m');
  });
}

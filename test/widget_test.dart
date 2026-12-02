import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:screentime_companion/app/screentime_companion_app.dart';
import 'package:screentime_companion/features/usage_tracking/domain/models/app_usage_entry.dart';
import 'package:screentime_companion/features/usage_tracking/domain/models/daily_usage.dart';
import 'package:screentime_companion/features/usage_tracking/domain/models/usage_report.dart';

import 'support/fake_usage_stats_repository.dart';

void main() {
  final now = DateTime.now();
  final startOfToday = DateTime(now.year, now.month, now.day);
  final report = UsageReport(
    start: startOfToday,
    end: now,
    generatedAt: now,
    totalUsageMillis: (5 * 60 + 42) * 60 * 1000,
    apps: const [
      AppUsageEntry(
        packageName: 'com.instagram.android',
        appName: 'Instagram',
        usageMillis: (1 * 60 + 45) * 60 * 1000,
        isSystemApp: false,
      ),
      AppUsageEntry(
        packageName: 'com.google.android.youtube',
        appName: 'YouTube',
        usageMillis: (1 * 60 + 20) * 60 * 1000,
        isSystemApp: true,
      ),
      AppUsageEntry(
        packageName: 'com.whatsapp',
        appName: 'WhatsApp',
        usageMillis: 55 * 60 * 1000,
        isSystemApp: false,
      ),
      AppUsageEntry(
        packageName: 'com.android.chrome',
        appName: 'Chrome',
        usageMillis: 42 * 60 * 1000,
        isSystemApp: true,
      ),
      AppUsageEntry(
        packageName: 'com.other.apps',
        appName: 'Other apps',
        usageMillis: 60 * 60 * 1000,
        isSystemApp: false,
      ),
    ],
  );

  final dailyTotals = List.generate(7, (index) {
    return DailyUsage(
      date: startOfToday.subtract(Duration(days: 6 - index)),
      usageMillis: (3 + index) * 60 * 60 * 1000,
    );
  });

  Future<FakeUsageStatsRepository> pumpApp(
    WidgetTester tester, {
    bool hasAccess = true,
    Size size = const Size(420, 900),
  }) async {
    final repository = FakeUsageStatsRepository(
      hasAccess: hasAccess,
      report: report,
      dailyTotals: dailyTotals,
    );

    await tester.binding.setSurfaceSize(size);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(ScreenTimeCompanionApp(repository: repository));
    await tester.pumpAndSettle();

    return repository;
  }

  testWidgets('asks for usage access when permission is missing', (
    tester,
  ) async {
    await pumpApp(tester, hasAccess: false);

    expect(find.text('Enable usage access'), findsOneWidget);
    expect(
      find.text('Turn screen time into something you can talk about.'),
      findsOneWidget,
    );
  });

  testWidgets('moves to the dashboard after access is granted', (tester) async {
    final repository = await pumpApp(tester, hasAccess: false);

    repository.hasAccess = true;
    await tester.ensureVisible(find.textContaining('check again'));
    await tester.tap(find.textContaining('check again'));
    await tester.pumpAndSettle();

    expect(find.text('TOTAL APP USAGE'), findsOneWidget);
    expect(find.text('5h 42m'), findsOneWidget);
    expect(find.text('Most used apps'), findsOneWidget);
    expect(find.text('Instagram'), findsWidgets);
  });

  testWidgets('dashboard opens the full searchable app list', (tester) async {
    await pumpApp(tester);

    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pumpAndSettle();
    await tester.tap(find.text('See all'));
    await tester.pumpAndSettle();

    expect(find.text('App usage'), findsOneWidget);
    expect(find.text('Search installed apps'), findsOneWidget);
    expect(find.text('Instagram'), findsOneWidget);
  });

  testWidgets('dashboard fits a 360-wide phone without overflow', (
    tester,
  ) async {
    await pumpApp(tester, size: const Size(360, 800));

    expect(tester.takeException(), isNull);
    expect(find.text('TOTAL APP USAGE'), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('See all'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Search installed apps'), findsOneWidget);
  });
}

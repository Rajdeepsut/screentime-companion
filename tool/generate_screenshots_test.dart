// Generates the documentation screenshots from the real Flutter widgets.
//
// This file lives outside `test/` so it is not part of the normal test suite.
// Refresh the images after intentional UI changes:
//
//   flutter test tool/generate_screenshots_test.dart --update-goldens
//
// The screenshots use clearly labelled sample data, never a real person's
// usage history.

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:screentime_companion/app/screentime_companion_app.dart';
import 'package:screentime_companion/features/usage_tracking/domain/models/app_usage_entry.dart';
import 'package:screentime_companion/features/usage_tracking/domain/models/daily_usage.dart';
import 'package:screentime_companion/features/usage_tracking/domain/models/usage_report.dart';

import '../test/support/fake_usage_stats_repository.dart';

void main() {
  setUpAll(_loadFonts);

  testWidgets('generate documentation screenshots', (tester) async {
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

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
          packageName: 'com.spotify.music',
          appName: 'Spotify',
          usageMillis: 30 * 60 * 1000,
          isSystemApp: false,
        ),
        AppUsageEntry(
          packageName: 'com.other.apps',
          appName: 'Other apps',
          usageMillis: 30 * 60 * 1000,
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
    final repository = FakeUsageStatsRepository(
      hasAccess: true,
      report: report,
      dailyTotals: dailyTotals,
    );

    const goldenKey = Key('documentation-screenshot');
    await tester.pumpWidget(
      RepaintBoundary(
        key: goldenKey,
        child: ScreenTimeCompanionApp(repository: repository),
      ),
    );
    await tester.pumpAndSettle();

    await expectLater(
      find.byKey(goldenKey),
      matchesGoldenFile('../docs/images/dashboard.png'),
    );

    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pumpAndSettle();

    await expectLater(
      find.byKey(goldenKey),
      matchesGoldenFile('../docs/images/dashboard-insights.png'),
    );

    await tester.tap(find.text('See all'));
    await tester.pumpAndSettle();

    await expectLater(
      find.byKey(goldenKey),
      matchesGoldenFile('../docs/images/app-list.png'),
    );

    // Dispose the dashboard so the onboarding screen starts with fresh state.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await tester.pumpWidget(
      RepaintBoundary(
        key: goldenKey,
        child: ScreenTimeCompanionApp(
          key: const ValueKey('permission-preview'),
          repository: FakeUsageStatsRepository(
            hasAccess: false,
            report: report,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await expectLater(
      find.byKey(goldenKey),
      matchesGoldenFile('../docs/images/permission.png'),
    );
  });
}

Future<void> _loadFonts() async {
  final flutterRoot =
      Platform.environment['FLUTTER_ROOT'] ?? _flutterRootFromDartExecutable();
  if (flutterRoot == null) return;

  final fontsDirectory = Directory(
    '$flutterRoot/bin/cache/artifacts/material_fonts',
  );
  if (!fontsDirectory.existsSync()) return;

  Future<void> load(String family, List<String> files) async {
    final loader = FontLoader(family);
    var found = false;
    for (final file in files) {
      final font = File('${fontsDirectory.path}/$file');
      if (!font.existsSync()) continue;
      found = true;
      final bytes = font.readAsBytesSync();
      loader.addFont(Future.value(ByteData.sublistView(bytes)));
    }
    if (found) await loader.load();
  }

  await load('Roboto', [
    'roboto-regular.ttf',
    'roboto-medium.ttf',
    'roboto-bold.ttf',
  ]);
  await load('MaterialIcons', ['materialicons-regular.otf']);
}

String? _flutterRootFromDartExecutable() {
  var directory = File(Platform.resolvedExecutable).parent;
  for (var index = 0; index < 5; index++) {
    directory = directory.parent;
  }
  return directory.path;
}

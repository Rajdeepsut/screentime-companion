import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../features/usage_tracking/data/usage_stats_repository_impl.dart';
import '../features/usage_tracking/domain/repositories/usage_stats_repository.dart';
import '../features/usage_tracking/presentation/screens/usage_gate.dart';

class ScreenTimeCompanionApp extends StatelessWidget {
  const ScreenTimeCompanionApp({super.key, this.repository});

  /// Injected only by tests. Production uses the Android method-channel
  /// repository.
  final UsageStatsRepository? repository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ScreenTime Companion',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      // MaterialApp's root DefaultTextStyle is intentionally a monospace error
      // style. Supply the theme's body style so bare TextStyles (chips, step
      // numbers, buttons) inherit the app typeface instead of that fallback.
      builder: (context, child) {
        return DefaultTextStyle(
          style: Theme.of(context).textTheme.bodyMedium ?? const TextStyle(),
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: UsageGate(repository: repository ?? UsageStatsRepositoryImpl()),
    );
  }
}

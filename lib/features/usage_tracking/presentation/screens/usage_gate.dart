import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_backdrop.dart';
import '../../../../core/widgets/app_mark.dart';
import '../../domain/repositories/usage_stats_repository.dart';
import '../controllers/usage_controller.dart';
import 'permission_screen.dart';
import 'usage_dashboard_screen.dart';

/// Owns the usage controller and decides whether to show onboarding, the
/// dashboard, or a recoverable error screen.
class UsageGate extends StatefulWidget {
  const UsageGate({super.key, required this.repository});

  final UsageStatsRepository repository;

  @override
  State<UsageGate> createState() => _UsageGateState();
}

class _UsageGateState extends State<UsageGate> with WidgetsBindingObserver {
  late final UsageController _controller;
  bool _wasBackgrounded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _controller = UsageController(repository: widget.repository);
    _controller.initialize();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _wasBackgrounded = true;
      return;
    }

    if (state == AppLifecycleState.resumed && _wasBackgrounded) {
      _wasBackgrounded = false;
      // Returning from Android Settings is the common path here. Rechecking
      // permission prevents the app from showing stale "denied" state.
      _controller.refresh();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        if (_controller.isStarting ||
            (_controller.accessStatus == UsageAccessStatus.unknown &&
                _controller.isBusy)) {
          return const _LaunchScreen();
        }

        return switch (_controller.accessStatus) {
          UsageAccessStatus.denied => PermissionScreen(
            isChecking: _controller.isBusy,
            message: _controller.errorMessage,
            onEnable: _controller.openUsageAccessSettings,
            onCheckAgain: _controller.refresh,
          ),
          UsageAccessStatus.unknown => _AccessErrorScreen(
            message:
                _controller.errorMessage ??
                'ScreenTime Companion could not check Android usage access.',
            isRetrying: _controller.isBusy,
            onRetry: _controller.refresh,
          ),
          UsageAccessStatus.granted => UsageDashboardScreen(
            controller: _controller,
          ),
        };
      },
    );
  }
}

class _LaunchScreen extends StatelessWidget {
  const _LaunchScreen();

  @override
  Widget build(BuildContext context) {
    return const AppBackdrop(
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppMark(size: 58),
            SizedBox(height: 22),
            Text(
              'ScreenTime Companion',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 17,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.2,
              ),
            ),
            SizedBox(height: 18),
            SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AccessErrorScreen extends StatelessWidget {
  const _AccessErrorScreen({
    required this.message,
    required this.isRetrying,
    required this.onRetry,
  });

  final String message;
  final bool isRetrying;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return AppBackdrop(
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AppWordmark(),
              const Spacer(),
              Container(
                width: 64,
                height: 64,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.danger.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.danger.withValues(alpha: 0.25),
                  ),
                ),
                child: const Icon(
                  Icons.shield_moon_outlined,
                  color: AppColors.danger,
                  size: 30,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'We hit a permissions\nroadblock.',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: 12),
              Text(message, style: Theme.of(context).textTheme.bodyLarge),
              const SizedBox(height: 28),
              FilledButton(
                onPressed: isRetrying
                    ? null
                    : () {
                        onRetry();
                      },
                child: isRetrying
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Try again'),
              ),
              const Spacer(),
              const Text(
                'No usage data has been read or uploaded.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textMuted, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

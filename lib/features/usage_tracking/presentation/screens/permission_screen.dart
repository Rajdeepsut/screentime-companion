import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_backdrop.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_mark.dart';

/// First-run permission experience. It explains exactly what Android's Usage
/// access grant does before sending the user to the system settings screen.
class PermissionScreen extends StatefulWidget {
  const PermissionScreen({
    super.key,
    required this.isChecking,
    required this.onEnable,
    required this.onCheckAgain,
    this.message,
  });

  final bool isChecking;
  final String? message;
  final Future<void> Function() onEnable;
  final Future<void> Function() onCheckAgain;

  @override
  State<PermissionScreen> createState() => _PermissionScreenState();
}

class _PermissionScreenState extends State<PermissionScreen> {
  bool _openingSettings = false;
  String? _localError;

  Future<void> _openSettings() async {
    if (_openingSettings) return;

    setState(() {
      _openingSettings = true;
      _localError = null;
    });

    try {
      await widget.onEnable();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _localError = error is Exception
            ? 'Android Settings could not be opened. Open Settings > Apps > '
                  'Special app access > Usage access manually.'
            : 'Could not open Android Settings. Please try again.';
      });
    } finally {
      if (mounted) setState(() => _openingSettings = false);
    }
  }

  Future<void> _checkAgain() async {
    if (_openingSettings || widget.isChecking) return;
    try {
      await widget.onCheckAgain();
    } catch (_) {
      if (!mounted) return;
      setState(
        () => _localError =
            'We could not check the permission. Please try again.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isBusy = _openingSettings || widget.isChecking;
    final message = _localError ?? widget.message;

    return AppBackdrop(
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - 48,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const AppWordmark(markSize: 34),
                        const Spacer(),
                        const _StatusPill(),
                      ],
                    ),
                    const SizedBox(height: 48),
                    Text(
                      'YOUR DATA, YOUR CALL',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 2,
                        fontSize: 10.5,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Turn screen time into something you can talk about.',
                      style: Theme.of(context).textTheme.displayMedium
                          ?.copyWith(
                            fontSize: 40,
                            height: 1.06,
                            letterSpacing: -1.7,
                          ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'ScreenTime Companion starts with one honest number: '
                      'your own app usage, measured locally by Android. No '
                      'account, no cloud, no guessing.',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 28),
                    const _TrustCard(),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        const Expanded(
                          child: _FeaturePill(
                            icon: Icons.phone_android_rounded,
                            label: 'On-device',
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: _FeaturePill(
                            icon: Icons.lock_outline_rounded,
                            label: 'Private',
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: _FeaturePill(
                            icon: Icons.tune_rounded,
                            label: 'You control',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),
                    const _Steps(),
                    if (message != null) ...[
                      const SizedBox(height: 18),
                      _MessageBox(message: message),
                    ],
                    const SizedBox(height: 28),
                    FilledButton(
                      onPressed: isBusy ? null : _openSettings,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (_openingSettings) ...[
                              const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(width: 10),
                            ] else ...[
                              const Icon(Icons.settings_rounded, size: 19),
                              const SizedBox(width: 9),
                            ],
                            Text(
                              _openingSettings
                                  ? 'Opening Settings…'
                                  : 'Enable usage access',
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: TextButton.icon(
                        onPressed: _openingSettings || widget.isChecking
                            ? null
                            : _checkAgain,
                        icon: widget.isChecking
                            ? const SizedBox(
                                width: 15,
                                height: 15,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.textSecondary,
                                ),
                              )
                            : const Icon(Icons.refresh_rounded, size: 18),
                        label: Text(
                          widget.isChecking
                              ? 'Checking permission…'
                              : "I've granted it — check again",
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: TextButton(
                        onPressed: () => _showPrivacyDetails(context),
                        child: const Text('Why does this need access?'),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Center(
                      child: Text(
                        'This milestone does not upload your usage data.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textMuted,
                          fontSize: 11.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _showPrivacyDetails(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.backgroundRaised,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 4, 24, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'The honest version',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 10),
                Text(
                  'Android exposes aggregate usage statistics through a '
                  'special permission called Usage access. That is the only '
                  'data source used in this milestone.',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 22),
                const _DetailRow(
                  icon: Icons.check_circle_outline_rounded,
                  title: 'What we read',
                  body:
                      'App names, package names, foreground usage durations, '
                      'and daily totals for the time window you select.',
                ),
                const _DetailRow(
                  icon: Icons.visibility_off_outlined,
                  title: 'What we never read',
                  body:
                      'Message contents, notifications, contacts, photos, '
                      'keystrokes, or anything shown inside another app.',
                ),
                const _DetailRow(
                  icon: Icons.info_outline_rounded,
                  title: 'What the number means',
                  body:
                      'This is foreground app usage. It is not an exact '
                      'measure of physical screen-on time, and some apps can '
                      'be counted at the same time in split screen.',
                ),
                const _DetailRow(
                  icon: Icons.toggle_on_outlined,
                  title: 'You stay in control',
                  body:
                      'You can revoke access at any time in Android Settings. '
                      'This build keeps all usage data on this device.',
                ),
                const SizedBox(height: 8),
                Text(
                  'Settings labels differ slightly between Android phone '
                  'makers. Look for "Usage access" under Special app access.',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: AppColors.textMuted),
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Got it'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: AppColors.border),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.lock_rounded, size: 12, color: AppColors.mint),
          SizedBox(width: 6),
          Text(
            'LOCAL ONLY',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 9,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.1,
            ),
          ),
        ],
      ),
    );
  }
}

class _TrustCard extends StatelessWidget {
  const _TrustCard();

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(18),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [AppColors.primary.withValues(alpha: 0.17), AppColors.surface],
      ),
      borderColor: AppColors.primary.withValues(alpha: 0.25),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.shield_outlined,
              color: AppColors.primary,
              size: 23,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Powered by Android, not surveillance',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 5),
                Text(
                  'We ask Android for your usage statistics. Android decides '
                  'what is available, and you can revoke it whenever you want.',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: AppColors.textSecondary, height: 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FeaturePill extends StatelessWidget {
  const _FeaturePill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Icon(icon, size: 18, color: AppColors.secondary),
          const SizedBox(height: 6),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _Steps extends StatelessWidget {
  const _Steps();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Three taps from here',
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontSize: 15),
        ),
        const SizedBox(height: 14),
        const _Step(
          number: '01',
          title: 'Open Android Settings',
          body: 'Tap the button below. Look under Usage access.',
        ),
        const _Step(
          number: '02',
          title: 'Find ScreenTime Companion',
          body: 'Turn on "Allow usage access" for this app.',
        ),
        const _Step(
          number: '03',
          title: 'Come back here',
          body: 'We will detect the permission automatically.',
          isLast: true,
        ),
      ],
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({
    required this.number,
    required this.title,
    required this.body,
    this.isLast = false,
  });

  final String number;
  final String title;
  final String body;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.surfaceElevated,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.borderStrong),
                ),
                child: Text(
                  number,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 1,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    color: AppColors.border,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    body,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: AppColors.textMuted, height: 1.45),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageBox extends StatelessWidget {
  const _MessageBox({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.amber.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.amber.withValues(alpha: 0.22)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            size: 18,
            color: AppColors.amber,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: AppColors.textSecondary, height: 1.45),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.primary, size: 21),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: AppColors.textSecondary, height: 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// A soft, brand-coloured backdrop shared by the permission and dashboard
/// screens. The glows are pure gradients (no blur filters) to keep scrolling
/// smooth on lower-end phones.
class AppBackdrop extends StatelessWidget {
  const AppBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: AppColors.background),
        IgnorePointer(
          child: Stack(
            children: [
              Positioned(
                top: -170,
                right: -140,
                child: _Glow(
                  size: 420,
                  color: AppColors.primary.withValues(alpha: 0.24),
                ),
              ),
              Positioned(
                top: 260,
                left: -190,
                child: _Glow(
                  size: 380,
                  color: AppColors.secondary.withValues(alpha: 0.11),
                ),
              ),
              Positioned(
                bottom: -180,
                right: -100,
                child: _Glow(
                  size: 380,
                  color: AppColors.primaryDeep.withValues(alpha: 0.13),
                ),
              ),
            ],
          ),
        ),
        child,
      ],
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color, color.withValues(alpha: 0)],
          stops: const [0, 1],
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../../../../core/formatters/date_formatters.dart';
import '../../../../core/formatters/duration_formatter.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/models/usage_range.dart';
import '../../domain/models/usage_report.dart';

class UsageHeroCard extends StatelessWidget {
  const UsageHeroCard({super.key, required this.report, required this.range});

  final UsageReport report;
  final UsageRange range;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label:
          'Total app usage ${formatTotalDuration(report.totalUsageMillis)}, '
          '${range.periodLabel}',
      child: AppCard(
        padding: EdgeInsets.zero,
        gradient: AppColors.heroGradient,
        borderColor: AppColors.primary.withValues(alpha: 0.3),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            children: [
              Positioned(
                right: -72,
                top: -88,
                child: Container(
                  width: 250,
                  height: 250,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppColors.primary.withValues(alpha: 0.34),
                        AppColors.primary.withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                right: 28,
                bottom: 44,
                child: _PulseBars(
                  values: report.apps
                      .take(3)
                      .map((app) => app.usageMillis)
                      .toList(growable: false),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.07),
                            borderRadius: BorderRadius.circular(99),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.09),
                            ),
                          ),
                          child: Text(
                            range.periodLabel.toUpperCase(),
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.3,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Tooltip(
                          message:
                              'The sum of foreground app usage reported by '
                              'Android. This is not exact physical screen-on '
                              'time.',
                          child: Icon(
                            Icons.info_outline_rounded,
                            size: 18,
                            color: AppColors.textMuted.withValues(alpha: 0.9),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 30),
                    const Text(
                      'TOTAL APP USAGE',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.7,
                      ),
                    ),
                    const SizedBox(height: 8),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        formatTotalDuration(report.totalUsageMillis),
                        style: Theme.of(context).textTheme.displayLarge,
                      ),
                    ),
                    const SizedBox(height: 9),
                    Text(
                      '${formatDateRange(report.start, report.end)}  ·  '
                      '${report.appCount} ${report.appCount == 1 ? 'app' : 'apps'}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 26),
                    Container(height: 1, color: AppColors.border),
                    const SizedBox(height: 15),
                    Row(
                      children: [
                        const Icon(
                          Icons.sync_rounded,
                          size: 14,
                          color: AppColors.textMuted,
                        ),
                        const SizedBox(width: 7),
                        Text(
                          'Updated ${formatTime(report.generatedAt)}',
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const Spacer(),
                        if (report.topApp != null)
                          Flexible(
                            child: Text(
                              'Top: ${report.topApp!.appName}',
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.right,
                              style: const TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A tiny abstract visual, derived from real app totals. It avoids a generic
/// stock illustration while staying subtle behind the primary number.
class _PulseBars extends StatelessWidget {
  const _PulseBars({required this.values});

  final List<int> values;

  @override
  Widget build(BuildContext context) {
    if (values.isEmpty) return const SizedBox.shrink();

    final maxValue = values.reduce((a, b) => a > b ? a : b);
    return IgnorePointer(
      child: SizedBox(
        width: 68,
        height: 52,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            for (var index = 0; index < values.length; index++) ...[
              if (index > 0) const SizedBox(width: 5),
              Container(
                width: 8,
                height: 18 + (34 * (values[index] / maxValue)).clamp(0, 34),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(
                    alpha: 0.22 + (index * 0.12),
                  ),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

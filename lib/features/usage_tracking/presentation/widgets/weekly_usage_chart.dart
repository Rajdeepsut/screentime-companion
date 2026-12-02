import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/formatters/date_formatters.dart';
import '../../../../core/formatters/duration_formatter.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/models/daily_usage.dart';

class WeeklyUsageChart extends StatelessWidget {
  const WeeklyUsageChart({
    super.key,
    required this.days,
    required this.averageUsageMillis,
  });

  final List<DailyUsage> days;
  final int? averageUsageMillis;

  @override
  Widget build(BuildContext context) {
    final maxUsage = days.fold<int>(
      0,
      (value, day) => math.max(value, day.usageMillis),
    );

    return AppCard(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Your daily rhythm',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Last 7 days · includes today so far',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textMuted,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
              if (averageUsageMillis != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.secondary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AppColors.secondary.withValues(alpha: 0.17),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text(
                        'AVG',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 8,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        formatTotalDuration(averageUsageMillis!),
                        style: const TextStyle(
                          color: AppColors.secondary,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 24),
          if (days.isEmpty)
            Container(
              height: 122,
              alignment: Alignment.center,
              child: const Text(
                'No daily usage recorded yet.',
                style: TextStyle(color: AppColors.textMuted, fontSize: 12),
              ),
            )
          else
            SizedBox(
              height: 134,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (var index = 0; index < days.length; index++)
                    Expanded(
                      child: _DayBar(
                        day: days[index],
                        maxUsage: maxUsage,
                        isToday: days[index].isSameDayAs(DateTime.now()),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _DayBar extends StatelessWidget {
  const _DayBar({
    required this.day,
    required this.maxUsage,
    required this.isToday,
  });

  final DailyUsage day;
  final int maxUsage;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final factor = maxUsage <= 0 ? 0.0 : day.usageMillis / maxUsage;
    final barHeight = day.usageMillis <= 0 ? 4.0 : 6 + (88 * factor);
    final localDate = day.date.toLocal();
    final label = formatShortWeekday(localDate);
    final duration = formatTotalDuration(day.usageMillis);

    return Semantics(
      label: '$label, $duration of app usage',
      child: Tooltip(
        message: '$label · $duration',
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              SizedBox(
                width: 15,
                height: 96,
                child: Stack(
                  alignment: Alignment.bottomCenter,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.backgroundRaised,
                        borderRadius: BorderRadius.circular(99),
                        border: Border.all(
                          color: AppColors.border.withValues(alpha: 0.7),
                        ),
                      ),
                    ),
                    // A short day still gets a visible baseline above 0.
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: barHeight),
                      duration: const Duration(milliseconds: 520),
                      curve: Curves.easeOutCubic,
                      builder: (context, height, _) {
                        return Container(
                          width: 15,
                          height: height.clamp(4, 96),
                          decoration: BoxDecoration(
                            gradient: isToday
                                ? AppColors.accentGradient
                                : const LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Color(0xFF4F7FFA),
                                      Color(0xFF284C9B),
                                    ],
                                  ),
                            borderRadius: BorderRadius.circular(99),
                            boxShadow: isToday
                                ? [
                                    BoxShadow(
                                      color: AppColors.primary.withValues(
                                        alpha: 0.3,
                                      ),
                                      blurRadius: 10,
                                      offset: const Offset(0, 3),
                                    ),
                                  ]
                                : null,
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                isToday ? 'Today' : label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: isToday ? AppColors.textPrimary : AppColors.textMuted,
                  fontSize: 9.5,
                  fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

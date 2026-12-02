import 'package:material_ui/material_ui.dart';

import '../../../../core/formatters/date_formatters.dart';
import '../../../../core/formatters/duration_formatter.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_backdrop.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_mark.dart';
import '../../domain/models/usage_report.dart';
import '../controllers/usage_controller.dart';
import '../widgets/app_usage_tile.dart';
import '../widgets/data_honesty_note.dart';
import '../widgets/summary_metric_card.dart';
import '../widgets/usage_hero_card.dart';
import '../widgets/usage_range_selector.dart';
import '../widgets/weekly_usage_chart.dart';
import 'app_usage_screen.dart';

class UsageDashboardScreen extends StatelessWidget {
  const UsageDashboardScreen({super.key, required this.controller});

  final UsageController controller;

  @override
  Widget build(BuildContext context) {
    final report = controller.report;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppBackdrop(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: RefreshIndicator(
                onRefresh: controller.refresh,
                color: AppColors.primary,
                backgroundColor: AppColors.surfaceElevated,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
                  children: [
                    _Header(
                      isBusy: controller.isBusy,
                      onRefresh: () {
                        controller.refresh();
                      },
                    ),
                    const SizedBox(height: 30),
                    Text(
                      formatLongDate(DateTime.now()).toUpperCase(),
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.6,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Your day, in perspective.',
                      style: Theme.of(context).textTheme.headlineLarge,
                    ),
                    const SizedBox(height: 22),
                    UsageRangeSelector(
                      selected: controller.selectedRange,
                      onChanged: (range) {
                        controller.selectRange(range);
                      },
                    ),
                    const SizedBox(height: 14),
                    if (controller.errorMessage != null && report != null) ...[
                      _InlineErrorBanner(
                        message: controller.errorMessage!,
                        onRetry: () {
                          controller.refresh();
                        },
                      ),
                      const SizedBox(height: 14),
                    ],
                    if (report != null)
                      _DashboardBody(controller: controller, report: report)
                    else if (controller.isBusy)
                      const _LoadingBody()
                    else
                      _EmptyOrErrorBody(
                        message:
                            controller.errorMessage ??
                            'No usage data is available for this range yet.',
                        onRetry: () {
                          controller.refresh();
                        },
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.isBusy, required this.onRefresh});

  final bool isBusy;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const AppWordmark(markSize: 34),
        const Spacer(),
        Tooltip(
          message: isBusy ? 'Refreshing usage data' : 'Refresh usage data',
          child: IconButton(
            onPressed: isBusy ? null : onRefresh,
            icon: isBusy
                ? const SizedBox(
                    width: 17,
                    height: 17,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.textSecondary,
                    ),
                  )
                : const Icon(Icons.refresh_rounded, size: 21),
          ),
        ),
      ],
    );
  }
}

class _DashboardBody extends StatelessWidget {
  const _DashboardBody({required this.controller, required this.report});

  final UsageController controller;
  final UsageReport report;

  @override
  Widget build(BuildContext context) {
    final topApps = report.apps.take(5).toList(growable: false);
    final topApp = report.topApp;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        UsageHeroCard(report: report, range: controller.selectedRange),
        const SizedBox(height: 12),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: SummaryMetricCard(
                  label: 'Daily average',
                  value: formatTotalDuration(
                    controller.averageDailyUsageMillis ?? 0,
                  ),
                  detail: 'Across the last 7 days',
                  icon: Icons.calendar_view_week_rounded,
                  accent: AppColors.secondary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SummaryMetricCard(
                  label: 'Top app',
                  value: topApp?.appName ?? 'No apps yet',
                  detail: topApp == null
                      ? 'Nothing recorded'
                      : '${formatUsageDuration(topApp.usageMillis)} in '
                            '${controller.selectedRange.periodLabel.toLowerCase()}',
                  icon: Icons.local_fire_department_outlined,
                  accent: AppColors.amber,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        WeeklyUsageChart(
          days: controller.dailyTotals,
          averageUsageMillis: controller.averageDailyUsageMillis,
        ),
        const SizedBox(height: 12),
        AppCard(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Most used apps',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          controller.selectedRange.periodLabel,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: AppColors.textMuted,
                                fontSize: 11.5,
                              ),
                        ),
                      ],
                    ),
                  ),
                  if (report.apps.isNotEmpty)
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (context) => AppUsageScreen(
                              report: report,
                              rangeLabel: controller.selectedRange.periodLabel,
                            ),
                          ),
                        );
                      },
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('See all'),
                          SizedBox(width: 3),
                          Icon(Icons.arrow_forward_rounded, size: 15),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              if (topApps.isEmpty)
                const _NoApps()
              else
                for (var index = 0; index < topApps.length; index++) ...[
                  AppUsageTile(
                    entry: topApps[index],
                    totalUsageMillis: report.totalUsageMillis,
                  ),
                  if (index != topApps.length - 1) const Divider(indent: 53),
                ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        const DataHonestyNote(),
        const SizedBox(height: 18),
        const Center(
          child: Text(
            'LOCAL-FIRST  ·  ANDROID USAGE ACCESS',
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: 8.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.3,
            ),
          ),
        ),
      ],
    );
  }
}

class _NoApps extends StatelessWidget {
  const _NoApps();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 26),
      alignment: Alignment.center,
      child: Column(
        children: [
          const Icon(Icons.apps_rounded, size: 28, color: AppColors.textMuted),
          const SizedBox(height: 10),
          Text(
            'No app usage in this range yet.',
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}

class _LoadingBody extends StatelessWidget {
  const _LoadingBody();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 360,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 26,
              height: 26,
              child: CircularProgressIndicator(
                strokeWidth: 2.2,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Reading your Android usage…',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'This stays on your phone.',
              style: TextStyle(color: AppColors.textMuted, fontSize: 11.5),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyOrErrorBody extends StatelessWidget {
  const _EmptyOrErrorBody({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: AppCard(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.amber.withValues(alpha: 0.09),
                borderRadius: BorderRadius.circular(15),
              ),
              child: const Icon(
                Icons.query_stats_rounded,
                color: AppColors.amber,
                size: 24,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Usage data is out of reach.',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(message, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: onRetry,
                child: const Text('Try again'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InlineErrorBanner extends StatelessWidget {
  const _InlineErrorBanner({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
      decoration: BoxDecoration(
        color: AppColors.amber.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.amber.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.info_outline_rounded,
            color: AppColors.amber,
            size: 18,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: AppColors.textSecondary),
            ),
          ),
          IconButton(
            tooltip: 'Retry',
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }
}

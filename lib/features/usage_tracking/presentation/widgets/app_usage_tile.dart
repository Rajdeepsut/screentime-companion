import 'package:material_ui/material_ui.dart';

import '../../../../core/formatters/duration_formatter.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/models/app_usage_entry.dart';

class AppUsageTile extends StatelessWidget {
  const AppUsageTile({
    super.key,
    required this.entry,
    required this.totalUsageMillis,
    this.showDivider = true,
  });

  final AppUsageEntry entry;
  final int totalUsageMillis;
  final bool showDivider;

  static const _avatarColours = [
    Color(0xFF7A5CFF),
    Color(0xFF2F8FFF),
    Color(0xFF27B8A7),
    Color(0xFFE56B8F),
    Color(0xFFE29A45),
    Color(0xFF4D7CFE),
  ];

  @override
  Widget build(BuildContext context) {
    final share = entry.shareOfTotal(totalUsageMillis);
    final percent = (share * 100).round();
    final avatarColor =
        _avatarColours[entry.packageName.hashCode.abs() %
            _avatarColours.length];
    final initial = entry.appName.trim().isEmpty
        ? '?'
        : entry.appName.trim()[0].toUpperCase();

    return Semantics(
      label:
          '${entry.appName}, ${formatUsageDuration(entry.usageMillis)}, '
          '$percent percent of app usage',
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 11),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: avatarColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(13),
                border: Border.all(color: avatarColor.withValues(alpha: 0.22)),
              ),
              child: Text(
                initial,
                style: TextStyle(
                  color: avatarColor,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          entry.appName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        formatUsageDuration(entry.usageMillis),
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(99),
                          child: SizedBox(
                            height: 4,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                const ColoredBox(
                                  color: AppColors.backgroundRaised,
                                ),
                                FractionallySizedBox(
                                  alignment: Alignment.centerLeft,
                                  widthFactor: share,
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          avatarColor,
                                          avatarColor.withValues(alpha: 0.55),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      SizedBox(
                        width: 32,
                        child: Text(
                          '$percent%',
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 9.5,
                            fontWeight: FontWeight.w600,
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
    );
  }
}

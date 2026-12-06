import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/theme/app_palette.dart';
import 'package:shiftly/features/dashboard/domain/entities/manager_dashboard_summary.dart';

class ManagerPunctualityCard extends StatelessWidget {
  const ManagerPunctualityCard({required this.summary, super.key});
  final ManagerDashboardSummary summary;

  @override
  Widget build(BuildContext context) {
    if (summary.totalCheckInsMonth <= 0) return const SizedBox.shrink();
    final palette = AppPalette.of(context);
    final theme = Theme.of(context);
    final rate = summary.punctualityRateMonth;
    final badgeColor = rate >= 90
        ? Colors.green.shade700
        : (rate >= 75 ? Colors.orange.shade700 : theme.colorScheme.error);
    final onTime = (summary.totalCheckInsMonth - summary.lateCountMonth).clamp(0, summary.totalCheckInsMonth);
    final top = summary.topPunctualEmployee;

    return Card(
      key: const Key('manager-punctuality-card'),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: palette.borderColor),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.verified_outlined, size: 20, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    context.tr('Monthly punctuality'),
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: badgeColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '$rate%',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: badgeColor,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${context.tr('On-time check-ins')}: $onTime / ${summary.totalCheckInsMonth} · ${context.tr('Late')}: ${summary.lateCountMonth}',
              style: theme.textTheme.bodySmall?.copyWith(color: palette.textSecondary),
            ),
            if (top != null) ...[
              const Divider(height: 22),
              Row(
                children: [
                  Icon(Icons.emoji_events_outlined, size: 20, color: Colors.amber.shade700),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.tr('Top punctual employee'),
                          style: theme.textTheme.labelSmall?.copyWith(color: palette.textSecondary),
                        ),
                        Text(
                          top.fullName,
                          style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${top.punctualityRate}%',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

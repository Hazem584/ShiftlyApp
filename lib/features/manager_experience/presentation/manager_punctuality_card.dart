import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/theme/app_palette.dart';
import 'package:shiftly/core/widgets/animated_band.dart';
import 'package:shiftly/features/dashboard/domain/entities/manager_dashboard_summary.dart';

import 'manager_punctuality_header.dart';
import 'top_punctual_employee.dart';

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
    final onTime = (summary.totalCheckInsMonth - summary.lateCountMonth).clamp(
      0,
      summary.totalCheckInsMonth,
    );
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
            managerPunctualityHeader(
              context,
              rate: rate,
              badgeColor: badgeColor,
            ),
            const SizedBox(height: 8),
            Text(
              '${context.tr('On-time check-ins')}: $onTime / ${summary.totalCheckInsMonth} · ${context.tr('Late')}: ${summary.lateCountMonth}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: palette.textSecondary,
              ),
            ),
            const SizedBox(height: 10),
            AnimatedBand([
              ((rate / 100).clamp(0.0, 1.0), badgeColor),
            ], track: badgeColor.withValues(alpha: 0.14)),
            if (top != null) ...[
              const Divider(height: 22),
              topPunctualEmployee(context, top.fullName, top.punctualityRate),
            ],
          ],
        ),
      ),
    );
  }
}

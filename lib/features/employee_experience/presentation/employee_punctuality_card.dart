import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/theme/app_palette.dart';
import 'package:shiftly/features/dashboard/domain/entities/employee_dashboard_summary.dart';

class EmployeePunctualityCard extends StatelessWidget {
  const EmployeePunctualityCard({required this.summary, super.key});
  final EmployeeDashboardSummary summary;

  @override
  Widget build(BuildContext context) {
    if (summary.totalCheckInsMonth <= 0) return const SizedBox.shrink();
    final palette = AppPalette.of(context);
    final theme = Theme.of(context);
    final rate = summary.punctualityRateMonth;
    final badgeColor = rate >= 90
        ? Colors.green.shade700
        : (rate >= 75 ? Colors.orange.shade700 : theme.colorScheme.error);
    return Card(
      key: const Key('employee-punctuality-card'),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: palette.borderColor),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: badgeColor.withValues(alpha: 0.12),
          child: Icon(Icons.verified_outlined, color: badgeColor),
        ),
        title: Text(
          context.tr('Monthly punctuality'),
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Text(
          '${context.tr('On-time check-ins')}: ${summary.onTimeCountMonth} / ${summary.totalCheckInsMonth} · ${context.tr('Late')}: ${summary.lateCountMonth}',
          style: theme.textTheme.bodySmall?.copyWith(
            color: palette.textSecondary,
          ),
        ),
        trailing: Text(
          '$rate%',
          style: theme.textTheme.titleMedium?.copyWith(
            color: badgeColor,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/models/pay_type.dart';
import 'package:shiftly/features/dashboard/domain/entities/employee_dashboard_summary.dart';

class EmployeeMyPayrollHero extends StatelessWidget {
  const EmployeeMyPayrollHero({
    required this.summary,
    required this.money,
    super.key,
  });

  final EmployeeDashboardSummary summary;
  final String Function(double) money;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(context.tr('Net payable'), style: theme.textTheme.labelMedium),
          const SizedBox(height: 4),
          Text(
            money(summary.netPayMonth),
            style: theme.textTheme.headlineSmall?.copyWith(
              color: colors.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (summary.projectedMonthlyPay > 0 &&
              summary.payType != PayType.monthly) ...[
            const SizedBox(height: 6),
            Text(
              '${context.tr('Estimated monthly')}: ${money(summary.projectedMonthlyPay)}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

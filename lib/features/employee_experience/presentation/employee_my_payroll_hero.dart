import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/models/pay_type.dart';
import 'package:shiftly/core/widgets/animated_number_text.dart';
import 'package:shiftly/core/widgets/motion_helpers.dart';
import 'package:shiftly/features/dashboard/domain/entities/employee_dashboard_summary.dart';

class EmployeeMyPayrollHero extends StatelessWidget {
  const EmployeeMyPayrollHero({
    required this.summary,
    required this.money,
    this.hidden = false,
    super.key,
  });

  final EmployeeDashboardSummary summary;
  final String Function(double) money;
  final bool hidden;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final style = theme.textTheme.headlineSmall?.copyWith(
      color: colors.primary,
      fontWeight: FontWeight.w800,
    );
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
          AnimatedSwitcher(
            duration: motionDuration(context, 220),
            transitionBuilder: (child, anim) => FadeTransition(
              opacity: anim,
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.94, end: 1).animate(anim),
                child: child,
              ),
            ),
            child: hidden
                ? Text(
                    money(summary.netPayMonth),
                    key: const ValueKey('salary-masked'),
                    style: style,
                  )
                : AnimatedNumberText(
                    key: const ValueKey('salary-visible'),
                    value: summary.netPayMonth,
                    format: money,
                    style: style,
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

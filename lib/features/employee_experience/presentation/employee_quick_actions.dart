import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/utils/app_haptics.dart';
import 'package:shiftly/core/widgets/animated_press_scale.dart';
import 'package:shiftly/features/dashboard/domain/entities/dashboard_data.dart';
import 'package:shiftly/features/dashboard/domain/entities/employee_dashboard_summary.dart';
import 'package:shiftly/features/employee_experience/presentation/employee_my_payroll_sheet.dart';

class EmployeeQuickActions extends StatelessWidget {
  const EmployeeQuickActions({
    super.key,
    required this.summary,
    required this.dashboard,
  });

  final EmployeeDashboardSummary summary;
  final EmployeeDashboardData dashboard;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final items = [
      (
        Icons.calendar_month_outlined,
        'Schedule',
        () => context.go('/employee?tab=shifts'),
      ),
      (
        Icons.account_balance_wallet_outlined,
        'My salary',
        () =>
            showEmployeeMyPayrollSheet(context, summary, dashboard: dashboard),
      ),
      (
        Icons.beach_access_outlined,
        'Leave',
        () => context.go('/employee?tab=leave'),
      ),
      (
        Icons.history_rounded,
        'History',
        () => context.go('/employee?tab=history'),
      ),
    ];
    return Row(
      key: const Key('employee-quick-actions'),
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: AnimatedPressScale(
              child: Material(
                color: colors.surfaceContainerHighest.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(14),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () {
                    hapticSelection();
                    items[i].$3();
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 4,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(items[i].$1, size: 22, color: colors.primary),
                        const SizedBox(height: 6),
                        Text(
                          context.tr(items[i].$2),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

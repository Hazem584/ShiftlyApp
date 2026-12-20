import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/dashboard/domain/entities/dashboard_data.dart';
import 'package:shiftly/features/dashboard/domain/entities/employee_dashboard_summary.dart';

import 'employee_payroll_actions.dart';
import 'employee_payroll_rows.dart';

Future<void> showEmployeeMyPayrollSheet(
  BuildContext context,
  EmployeeDashboardSummary s, {
  EmployeeDashboardData? dashboard,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => _EmployeeMyPayrollSheet(summary: s, dashboard: dashboard),
);

class _EmployeeMyPayrollSheet extends StatelessWidget {
  const _EmployeeMyPayrollSheet({required this.summary, this.dashboard});
  final EmployeeDashboardSummary summary;
  final EmployeeDashboardData? dashboard;

  @override
  Widget build(BuildContext context) {
    final c = summary.currency;
    String money(double v) => '${v.toStringAsFixed(2)} $c';
    final daily = summary.monthlySalary != null && summary.payrollWorkDays > 0
        ? summary.monthlySalary! / summary.payrollWorkDays
        : 0.0;
    final rows = payrollRows(context, summary, daily);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.tr('My salary & earnings'),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            for (final r in rows)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(child: Text(r.$1)),
                    const SizedBox(width: 8),
                    Flexible(child: Text(r.$2, textAlign: TextAlign.end)),
                  ],
                ),
              ),
            const Divider(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  context.tr('Net payable'),
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
                Text(
                  money(summary.netPayMonth),
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            payrollActions(context, summary, dashboard, daily),
          ],
        ),
      ),
    );
  }
}

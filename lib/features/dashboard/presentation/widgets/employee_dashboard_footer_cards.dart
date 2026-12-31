import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/widgets/motion_entry.dart';
import 'package:shiftly/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:shiftly/features/employee_experience/presentation/employee_my_payroll_sheet.dart';
import 'package:shiftly/features/employee_experience/presentation/employee_punctuality_card.dart';
import 'package:shiftly/features/employee_experience/presentation/employee_tasks_preview.dart';
import 'package:shiftly/features/employee_experience/presentation/employee_tile.dart';
import 'package:shiftly/features/salary_expenses/presentation/open_salary_expenses.dart';

class EmployeeDashboardFooterCards extends StatelessWidget {
  const EmployeeDashboardFooterCards({required this.data, super.key});

  final EmployeeDashboardData data;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      MotionEntry(
        order: 3,
        child: EmployeeTasksPreview(timezone: data.timezone),
      ),
      const SizedBox(height: 14),
      MotionEntry(
        order: 3,
        child: EmployeeTile(
          key: const Key('employee-my-payroll'),
          icon: Icons.account_balance_wallet_outlined,
          title: context.tr('My salary & earnings'),
          subtitle:
              '${context.tr('Net payable')}: ${data.summary.netPayMonth.toStringAsFixed(2)} ${data.summary.currency}',
          onTap: () => showEmployeeMyPayrollSheet(
            context,
            data.summary,
            dashboard: data,
          ),
        ),
      ),
      const SizedBox(height: 12),
      MotionEntry(
        order: 3,
        child: EmployeeTile(
          key: const Key('employee-salary-expenses'),
          icon: Icons.receipt_long_outlined,
          title: context.tr('Salary expenses'),
          subtitle: context.tr('Plan your monthly spending privately'),
          onTap: () => openSalaryExpensesScreen(
            context,
            summary: data.summary,
            dashboard: data,
          ),
        ),
      ),
      if (data.summary.totalCheckInsMonth > 0) ...[
        const SizedBox(height: 16),
        MotionEntry(
          order: 3,
          child: EmployeePunctualityCard(summary: data.summary),
        ),
      ],
    ],
  );
}

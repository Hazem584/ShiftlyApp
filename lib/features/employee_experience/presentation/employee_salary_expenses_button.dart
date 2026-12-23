import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/dashboard/domain/entities/dashboard_data.dart';
import 'package:shiftly/features/dashboard/domain/entities/employee_dashboard_summary.dart';
import 'package:shiftly/features/salary_expenses/presentation/open_salary_expenses.dart';

Widget buildSalaryExpensesActionButton(
  BuildContext context,
  EmployeeDashboardSummary summary,
  EmployeeDashboardData? dashboard,
) => OutlinedButton.icon(
  key: const Key('employee-open-salary-expenses'),
  onPressed: () {
    final nav = Navigator.of(context)..pop();
    openSalaryExpensesScreen(
      nav.context,
      summary: summary,
      dashboard: dashboard,
    );
  },
  icon: const Icon(Icons.receipt_long_outlined, size: 18),
  label: Text(context.tr('Salary expenses')),
);

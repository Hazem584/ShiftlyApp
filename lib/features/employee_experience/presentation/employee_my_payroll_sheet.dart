import 'package:flutter/material.dart';
import 'package:shiftly/core/widgets/motion_helpers.dart';
import 'package:shiftly/features/dashboard/domain/entities/dashboard_data.dart';
import 'package:shiftly/features/dashboard/domain/entities/employee_dashboard_summary.dart';
import 'package:shiftly/features/employee_experience/presentation/employee_my_payroll_sheet_state.dart';

Future<void> showEmployeeMyPayrollSheet(
  BuildContext context,
  EmployeeDashboardSummary s, {
  EmployeeDashboardData? dashboard,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  sheetAnimationStyle: sheetMotion(context),
  showDragHandle: true,
  builder: (_) => EmployeeMyPayrollSheet(summary: s, dashboard: dashboard),
);

class EmployeeMyPayrollSheet extends StatefulWidget {
  const EmployeeMyPayrollSheet({
    super.key,
    required this.summary,
    this.dashboard,
  });

  final EmployeeDashboardSummary summary;
  final EmployeeDashboardData? dashboard;

  @override
  State<EmployeeMyPayrollSheet> createState() => EmployeeMyPayrollSheetState();
}

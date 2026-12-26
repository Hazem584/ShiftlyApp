import 'package:flutter/material.dart';
import 'package:shiftly/features/dashboard/domain/entities/employee_dashboard_summary.dart';
import 'package:shiftly/features/employee_experience/presentation/employee_payroll_breakdown_sheet_state.dart';
import 'package:shiftly/features/employee_experience/presentation/employee_payroll_row.dart';

Future<void> showEmployeePayrollBreakdownSheet(
  BuildContext context, {
  required PayrollBreakdownKind kind,
  required EmployeeDashboardSummary summary,
  required String? workspaceId,
  required DateTime monthDate,
  required double dailyRate,
  required bool hidden,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => EmployeePayrollBreakdownSheet(
    kind: kind,
    summary: summary,
    workspaceId: workspaceId,
    monthDate: monthDate,
    dailyRate: dailyRate,
    hidden: hidden,
  ),
);

class EmployeePayrollBreakdownSheet extends StatefulWidget {
  const EmployeePayrollBreakdownSheet({
    super.key,
    required this.kind,
    required this.summary,
    required this.workspaceId,
    required this.monthDate,
    required this.dailyRate,
    required this.hidden,
  });

  final PayrollBreakdownKind kind;
  final EmployeeDashboardSummary summary;
  final String? workspaceId;
  final DateTime monthDate;
  final double dailyRate;
  final bool hidden;

  @override
  State<EmployeePayrollBreakdownSheet> createState() =>
      EmployeePayrollBreakdownSheetState();
}

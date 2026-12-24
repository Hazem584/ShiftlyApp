import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/session/session_coordinator.dart';
import 'package:shiftly/features/dashboard/domain/entities/dashboard_data.dart';
import 'package:shiftly/features/dashboard/domain/entities/employee_dashboard_summary.dart';
import 'package:shiftly/features/payroll/domain/payslip_input.dart';
import 'package:shiftly/features/payroll/presentation/book_home.dart';
import 'package:shiftly/features/payroll/presentation/employee_payroll_history_sheet.dart';
import 'package:shiftly/features/payroll/presentation/payslip_export_action.dart';
import 'package:shiftly/features/payroll/presentation/request_advance_dialog.dart';

import 'employee_salary_expenses_button.dart';

Widget payrollActions(
  BuildContext context,
  EmployeeDashboardSummary summary,
  EmployeeDashboardData? dashboard,
  double daily,
) {
  final member = context.read<SessionCoordinator?>()?.state.activeMembership;
  final workspaceId = member?.workspace.id;
  final workspaceName = member?.workspace.name ?? 'Shiftly';
  final c = summary.currency;
  return Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      if (workspaceId != null)
        employeeBookButton(context, workspaceId, workspaceName),
      if (workspaceId != null)
        FilledButton.icon(
          key: const Key('employee-request-advance'),
          onPressed: () {
            final navigator = Navigator.of(context);
            navigator.pop();
            showDialog<void>(
              context: navigator.context,
              builder: (_) =>
                  RequestAdvanceDialog(workspaceId: workspaceId, currency: c),
            );
          },
          icon: const Icon(Icons.request_quote_outlined, size: 18),
          label: Text(context.tr('Request advance')),
        ),
      if (workspaceId != null)
        buildSalaryExpensesActionButton(context, summary, dashboard),
      if (workspaceId != null)
        OutlinedButton.icon(
          onPressed: () {
            final navigator = Navigator.of(context);
            navigator.pop();
            showModalBottomSheet<void>(
              context: navigator.context,
              isScrollControlled: true,
              showDragHandle: true,
              builder: (_) =>
                  EmployeePayrollHistorySheet(workspaceId: workspaceId),
            );
          },
          icon: const Icon(Icons.history_rounded, size: 18),
          label: Text(context.tr('Advances, bonuses & penalties')),
        ),
      OutlinedButton.icon(
        key: const Key('employee-export-payslip'),
        onPressed: () => exportPayslipPdf(
          context,
          PayslipInput(
            workspaceName: workspaceName,
            employeeName: dashboard?.employee.fullName ?? 'Employee',
            jobTitle: dashboard?.employee.jobTitle,
            periodLabel: (dashboard?.date.length ?? 0) >= 7
                ? dashboard!.date.substring(0, 7)
                : 'Current month',
            currency: c,
            monthlySalary: summary.monthlySalary,
            payrollWorkDays: summary.payrollWorkDays,
            dailyRate: daily,
            hourlyRate: summary.hourlyRate,
            workedMinutes: summary.workedMinutesMonth,
            overtimeMinutes: summary.overtimeMinutesMonth,
            absentDays: summary.absentDaysMonth,
            lateCount: summary.lateCountMonth,
            lateMinutes: summary.lateMinutesMonth,
            basePay: summary.basePayMonth,
            overtimePay: summary.overtimePayMonth,
            bonuses: summary.bonusesMonth,
            absenceDeduction: summary.absenceDeductionMonth,
            lateDeduction: summary.lateDeductionMonth,
            penalties: summary.penaltiesMonth,
            advances: summary.advancesMonth,
            netPay: summary.netPayMonth,
          ),
        ),
        icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
        label: Text(context.tr('Payslip PDF')),
      ),
    ],
  );
}

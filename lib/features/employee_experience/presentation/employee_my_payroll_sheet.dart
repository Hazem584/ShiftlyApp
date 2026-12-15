import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/session/session_coordinator.dart';
import 'package:shiftly/features/dashboard/domain/entities/dashboard_data.dart';
import 'package:shiftly/features/dashboard/domain/entities/employee_dashboard_summary.dart';
import 'package:shiftly/features/payroll/domain/payslip_input.dart';
import 'package:shiftly/features/payroll/presentation/employee_payroll_history_sheet.dart';
import 'package:shiftly/features/payroll/presentation/payslip_export_action.dart';
import 'package:shiftly/features/payroll/presentation/request_advance_dialog.dart';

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
    final member = context.read<SessionCoordinator?>()?.state.activeMembership;
    final workspaceId = member?.workspace.id;
    final workspaceName = member?.workspace.name ?? 'Shiftly';
    final c = summary.currency;
    String money(double v) => '${v.toStringAsFixed(2)} $c';
    String hrs(int m) => '${(m / 60).toStringAsFixed(2)} ${context.tr('h')}';
    final daily = summary.monthlySalary != null && summary.payrollWorkDays > 0
        ? summary.monthlySalary! / summary.payrollWorkDays
        : 0.0;
    final rows = [
      (
        context.tr('Monthly salary'),
        summary.monthlySalary != null
            ? money(summary.monthlySalary!)
            : context.tr('Not set'),
      ),
      (context.tr('Payroll workdays per month'), '${summary.payrollWorkDays}'),
      (
        context.tr('Daily rate'),
        summary.monthlySalary != null ? money(daily) : context.tr('Not set'),
      ),
      (
        context.tr('Overtime hourly rate'),
        summary.hourlyRate > 0
            ? money(summary.hourlyRate)
            : context.tr('Not set'),
      ),
      (context.tr('Absent days'), '${summary.absentDaysMonth}'),
      (context.tr('Worked hours'), hrs(summary.workedMinutesMonth)),
      (context.tr('Extra shift hours'), hrs(summary.overtimeMinutesMonth)),
      (context.tr('Late minutes'), '${summary.lateMinutesMonth} ${context.tr('min')}'),
      (context.tr('Base pay'), '+ ${money(summary.basePayMonth)}'),
      (context.tr('Overtime pay'), '+ ${money(summary.overtimePayMonth)}'),
      if (summary.bonusesMonth > 0)
        (context.tr('Bonuses'), '+ ${money(summary.bonusesMonth)}'),
      (
        context.tr('Absence deduction'),
        '- ${money(summary.absenceDeductionMonth > 0 ? summary.absenceDeductionMonth : (summary.deductionsMonth - summary.lateDeductionMonth - summary.penaltiesMonth - summary.advancesMonth).clamp(0, double.infinity))}',
      ),
      if (summary.lateDeductionMonth > 0)
        (context.tr('Lateness deduction'), '- ${money(summary.lateDeductionMonth)}'),
      if (summary.penaltiesMonth > 0)
        (context.tr('Penalties'), '- ${money(summary.penaltiesMonth)}'),
      if (summary.advancesMonth > 0 || summary.pendingAdvancesCount > 0)
        (
          context.tr('Salary advances'),
          '- ${money(summary.advancesMonth)}${summary.pendingAdvancesCount > 0 ? ' (${summary.pendingAdvancesCount} ${context.tr('Pending')})' : ''}',
        ),
    ];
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
                    Text(r.$2),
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
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (workspaceId != null)
                  FilledButton.icon(
                    key: const Key('employee-request-advance'),
                    onPressed: () {
                      final navigator = Navigator.of(context);
                      navigator.pop();
                      showDialog<void>(
                        context: navigator.context,
                        builder: (_) => RequestAdvanceDialog(
                          workspaceId: workspaceId,
                          currency: c,
                        ),
                      );
                    },
                    icon: const Icon(Icons.request_quote_outlined, size: 18),
                    label: Text(context.tr('Request advance')),
                  ),
                if (workspaceId != null)
                  OutlinedButton.icon(
                    onPressed: () {
                      final navigator = Navigator.of(context);
                      navigator.pop();
                      showModalBottomSheet<void>(
                        context: navigator.context,
                        isScrollControlled: true,
                        showDragHandle: true,
                        builder: (_) => EmployeePayrollHistorySheet(
                          workspaceId: workspaceId,
                        ),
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
            ),
          ],
        ),
      ),
    );
  }
}

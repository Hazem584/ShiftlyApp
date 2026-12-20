import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/dashboard/domain/entities/employee_dashboard_summary.dart';

List<(String, String)> payrollRows(
  BuildContext context,
  EmployeeDashboardSummary summary,
  double daily,
) {
  final c = summary.currency;
  String money(double v) => '${v.toStringAsFixed(2)} $c';
  String hrs(int m) => '${(m / 60).toStringAsFixed(2)} ${context.tr('h')}';
  return [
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
    (context.tr('Overtime hours'), hrs(summary.overtimeMinutesMonth)),
    (
      context.tr('Late minutes'),
      '${summary.lateMinutesMonth} ${context.tr('min')}',
    ),
    (context.tr('Base pay'), '+ ${money(summary.basePayMonth)}'),
    (context.tr('Overtime pay'), '+ ${money(summary.overtimePayMonth)}'),
    if (summary.bonusesMonth > 0)
      (context.tr('Bonuses'), '+ ${money(summary.bonusesMonth)}'),
    (
      context.tr('Absence deduction'),
      '- ${money(summary.absenceDeductionMonth > 0 ? summary.absenceDeductionMonth : (summary.deductionsMonth - summary.lateDeductionMonth - summary.penaltiesMonth - summary.advancesMonth).clamp(0, double.infinity))}',
    ),
    if (summary.lateDeductionMonth > 0)
      (
        context.tr('Lateness deduction'),
        '- ${money(summary.lateDeductionMonth)}',
      ),
    if (summary.penaltiesMonth > 0)
      (context.tr('Penalties'), '- ${money(summary.penaltiesMonth)}'),
    if (summary.advancesMonth > 0 || summary.pendingAdvancesCount > 0)
      (
        context.tr('Salary advances'),
        '- ${money(summary.advancesMonth)}${summary.pendingAdvancesCount > 0 ? ' (${summary.pendingAdvancesCount} ${context.tr('Pending')})' : ''}',
      ),
  ];
}

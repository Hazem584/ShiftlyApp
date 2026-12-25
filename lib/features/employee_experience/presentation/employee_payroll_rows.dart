import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/models/pay_type.dart';
import 'package:shiftly/features/dashboard/domain/entities/employee_dashboard_summary.dart';

List<(String, String)> payrollRows(
  BuildContext context,
  EmployeeDashboardSummary summary,
  double daily, {
  bool hidden = false,
}) {
  final c = summary.currency;
  String money(double v) => hidden ? '••••••' : '${v.toStringAsFixed(2)} $c';
  String hrs(int m) => '${(m / 60).toStringAsFixed(2)} ${context.tr('h')}';
  final otHours = summary.overtimeMinutesMonth / 60;
  final otLabel = !hidden && summary.hourlyRate > 0 && otHours > 0
      ? '${otHours.toStringAsFixed(1)}h × ${summary.hourlyRate.toStringAsFixed(0)}'
      : context.tr('Overtime pay');
  final (rateLabel, rateVal) = switch (summary.payType) {
    PayType.daily => (
      'Daily rate',
      daily > 0 ? money(daily) : context.tr('Not set'),
    ),
    PayType.weekly => (
      'Weekly salary',
      summary.weeklySalary != null
          ? money(summary.weeklySalary!)
          : context.tr('Not set'),
    ),
    PayType.monthly => (
      'Monthly salary',
      summary.monthlySalary != null
          ? money(summary.monthlySalary!)
          : context.tr('Not set'),
    ),
  };
  final absDed = summary.absenceDeductionMonth > 0
      ? summary.absenceDeductionMonth
      : (summary.deductionsMonth -
                summary.lateDeductionMonth -
                summary.penaltiesMonth -
                summary.advancesMonth)
            .clamp(0.0, double.infinity);
  return [
    (context.tr('Pay schedule'), context.tr(payTypeLabel(summary.payType))),
    (context.tr(rateLabel), rateVal),
    if (summary.payType != PayType.daily)
      (
        context.tr('Daily rate'),
        daily > 0 ? money(daily) : context.tr('Not set'),
      ),
    (
      context.tr('Overtime hourly rate'),
      summary.hourlyRate > 0
          ? money(summary.hourlyRate)
          : context.tr('Not set'),
    ),
    if (summary.workedDaysMonth > 0)
      (context.tr('Attendance days'), '${summary.workedDaysMonth}'),
    (context.tr('Worked hours'), hrs(summary.workedMinutesMonth)),
    (context.tr('Overtime hours'), hrs(summary.overtimeMinutesMonth)),
    (
      context.tr('Late minutes'),
      '${summary.lateMinutesMonth} ${context.tr('min')}',
    ),
    (context.tr('Base pay'), '+ ${money(summary.basePayMonth)}'),
    (otLabel, '+ ${money(summary.overtimePayMonth)}'),
    if (summary.bonusesMonth > 0)
      (context.tr('Bonuses'), '+ ${money(summary.bonusesMonth)}'),
    if (summary.payType == PayType.monthly || absDed > 0)
      (context.tr('Absence deduction'), '- ${money(absDed)}'),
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

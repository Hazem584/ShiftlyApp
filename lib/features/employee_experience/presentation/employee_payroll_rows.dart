import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/models/pay_type.dart';
import 'package:shiftly/features/dashboard/domain/entities/employee_dashboard_summary.dart';
import 'package:shiftly/features/employee_experience/presentation/employee_payroll_deduction_rows.dart';
import 'package:shiftly/features/employee_experience/presentation/employee_payroll_row.dart';

List<EmployeePayrollRow> payrollRows(
  BuildContext context,
  EmployeeDashboardSummary s,
  double daily, {
  bool hidden = false,
}) {
  final c = s.currency;
  String money(double v) => hidden ? '••••••' : '${v.toStringAsFixed(2)} $c';
  String hrs(int m) => '${(m / 60).toStringAsFixed(2)} ${context.tr('h')}';
  final otHours = s.overtimeMinutesMonth / 60;
  final otLabel = !hidden && s.hourlyRate > 0 && otHours > 0
      ? '${otHours.toStringAsFixed(1)}h × ${s.hourlyRate.toStringAsFixed(0)}'
      : context.tr('Overtime pay');
  final (rateLabel, rateVal) = switch (s.payType) {
    PayType.daily => (
      'Daily rate',
      daily > 0 ? money(daily) : context.tr('Not set'),
    ),
    PayType.weekly => (
      'Weekly salary',
      s.weeklySalary != null ? money(s.weeklySalary!) : context.tr('Not set'),
    ),
    PayType.monthly => (
      'Monthly salary',
      s.monthlySalary != null ? money(s.monthlySalary!) : context.tr('Not set'),
    ),
  };
  return [
    payrollRow(context.tr('Pay schedule'), context.tr(payTypeLabel(s.payType))),
    payrollRow(context.tr(rateLabel), rateVal),
    if (s.payType != PayType.daily)
      payrollRow(
        context.tr('Daily rate'),
        daily > 0 ? money(daily) : context.tr('Not set'),
      ),
    payrollRow(
      context.tr('Overtime hourly rate'),
      s.hourlyRate > 0 ? money(s.hourlyRate) : context.tr('Not set'),
    ),
    if (s.workedDaysMonth > 0)
      payrollRow(context.tr('Attendance days'), '${s.workedDaysMonth}'),
    payrollRow(context.tr('Worked hours'), hrs(s.workedMinutesMonth)),
    payrollRow(context.tr('Overtime hours'), hrs(s.overtimeMinutesMonth)),
    payrollRow(
      context.tr('Late minutes'),
      '${s.lateMinutesMonth} ${context.tr('min')}',
      kind: PayrollBreakdownKind.lateness,
      key: s.lateDeductionMonth > 0 ? null : const Key('payroll-row-lateness'),
    ),
    payrollRow(context.tr('Base pay'), '+ ${money(s.basePayMonth)}', pos: true),
    payrollRow(
      otLabel,
      '+ ${money(s.overtimePayMonth)}',
      kind: PayrollBreakdownKind.overtime,
      key: const Key('payroll-row-overtime'),
      pos: true,
    ),
    ...payrollDeductionRows(context, s, money),
  ];
}

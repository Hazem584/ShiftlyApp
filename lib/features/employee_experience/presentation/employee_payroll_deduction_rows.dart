import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/models/pay_type.dart';
import 'package:shiftly/features/dashboard/domain/entities/employee_dashboard_summary.dart';
import 'package:shiftly/features/employee_experience/presentation/employee_payroll_row.dart';

EmployeePayrollRow payrollRow(
  String label,
  String value, {
  PayrollBreakdownKind? kind,
  Key? key,
  bool pos = false,
  bool neg = false,
}) => EmployeePayrollRow(
  label: label,
  value: value,
  breakdown: kind,
  tileKey: key,
  isPositive: pos,
  isNegative: neg,
);

List<EmployeePayrollRow> payrollDeductionRows(
  BuildContext context,
  EmployeeDashboardSummary s,
  String Function(double) money,
) {
  final absDed = s.absenceDeductionMonth > 0
      ? s.absenceDeductionMonth
      : (s.deductionsMonth -
                s.lateDeductionMonth -
                s.penaltiesMonth -
                s.advancesMonth)
            .clamp(0.0, double.infinity);
  return [
    if (s.bonusesMonth > 0)
      payrollRow(
        context.tr('Bonuses'),
        '+ ${money(s.bonusesMonth)}',
        kind: PayrollBreakdownKind.entries,
        pos: true,
      ),
    if (s.payType == PayType.monthly || absDed > 0)
      payrollRow(
        context.tr('Absence deduction'),
        '- ${money(absDed)}',
        kind: PayrollBreakdownKind.absence,
        key: const Key('payroll-row-absence'),
        neg: true,
      ),
    if (s.lateDeductionMonth > 0)
      payrollRow(
        context.tr('Lateness deduction'),
        '- ${money(s.lateDeductionMonth)}',
        kind: PayrollBreakdownKind.lateness,
        key: const Key('payroll-row-lateness'),
        neg: true,
      ),
    if (s.penaltiesMonth > 0)
      payrollRow(
        context.tr('Penalties'),
        '- ${money(s.penaltiesMonth)}',
        kind: PayrollBreakdownKind.entries,
        neg: true,
      ),
    if (s.advancesMonth > 0 || s.pendingAdvancesCount > 0)
      payrollRow(
        context.tr('Salary advances'),
        '- ${money(s.advancesMonth)}${s.pendingAdvancesCount > 0 ? ' (${s.pendingAdvancesCount} ${context.tr('Pending')})' : ''}',
        kind: PayrollBreakdownKind.entries,
        neg: true,
      ),
  ];
}

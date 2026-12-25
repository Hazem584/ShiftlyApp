import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/models/employee.dart';
import 'package:shiftly/features/employees/presentation/widgets/employee_detail.dart';

List<EmployeeDetail> buildEmployeeCompensationRows(
  BuildContext context,
  Employee employee,
) {
  String val(double? v) =>
      v != null ? v.toStringAsFixed(2) : context.tr('Not set');
  final (pLabel, pValue) = switch (employee.payType) {
    PayType.daily => ('Daily rate', employee.configuredDailyRate),
    PayType.weekly => ('Weekly salary', employee.weeklySalary),
    PayType.monthly => ('Monthly salary', employee.monthlySalary),
  };
  EmployeeDetail row(IconData icon, String title, String value) =>
      EmployeeDetail(icon: icon, title: context.tr(title), value: value);
  return [
    row(
      Icons.schedule_rounded,
      'Pay schedule',
      context.tr(payTypeLabel(employee.payType)),
    ),
    row(Icons.payments_outlined, pLabel, val(pValue)),
    row(
      Icons.access_time_outlined,
      'Standard shift hours',
      '${employee.standardShiftHours.toStringAsFixed(0)}h',
    ),
    row(Icons.timer_outlined, 'Overtime hourly rate', val(employee.hourlyRate)),
    if (employee.payType != PayType.daily)
      row(Icons.calculate_outlined, 'Daily rate', val(employee.dailyRate)),
  ];
}

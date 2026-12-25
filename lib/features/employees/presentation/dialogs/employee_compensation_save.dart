import 'package:flutter/material.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/models/employee.dart';
import 'package:shiftly/core/services/toast_service.dart';
import 'package:shiftly/features/employees/domain/repositories/employee_repository.dart';

bool _validAmount(String text, double? value) =>
    text.trim().isEmpty || (value != null && value.isFinite && value >= 0);

Future<bool> saveEmployeeCompensation(
  BuildContext context, {
  required String workspaceId,
  required String membershipId,
  required PayType payType,
  required String monthlyText,
  required String dailyText,
  required String weeklyText,
  required String weekDaysText,
  required String shiftHoursText,
  required String hourlyText,
  required String daysText,
}) async {
  final monthly = double.tryParse(monthlyText.trim());
  final daily = double.tryParse(dailyText.trim());
  final weekly = double.tryParse(weeklyText.trim());
  final hourly = double.tryParse(hourlyText.trim());
  final days = int.tryParse(daysText.trim());
  final wkDays = int.tryParse(weekDaysText.trim());
  final shift = double.tryParse(shiftHoursText.trim());
  if (days == null ||
      days < 1 ||
      days > 31 ||
      wkDays == null ||
      wkDays < 1 ||
      wkDays > 7 ||
      shift == null ||
      shift < 1 ||
      shift > 24 ||
      !_validAmount(monthlyText, monthly) ||
      !_validAmount(dailyText, daily) ||
      !_validAmount(weeklyText, weekly) ||
      !_validAmount(hourlyText, hourly)) {
    ToastService.error(
      context,
      message: 'Enter valid rates and 1–31 workdays.',
    );
    return false;
  }
  try {
    await getIt<EmployeeRepository>().updateCompensation(
      workspaceId: workspaceId,
      membershipId: membershipId,
      payType: payType,
      monthlySalary: payType == PayType.monthly ? monthly : null,
      dailyRate: payType == PayType.daily ? daily : null,
      weeklySalary: payType == PayType.weekly ? weekly : null,
      weeklyWorkDays: wkDays,
      standardShiftHours: shift,
      hourlyRate: hourly,
      payrollWorkDays: days,
    );
    return true;
  } catch (_) {
    if (context.mounted) {
      ToastService.error(context, message: 'Could not update compensation.');
    }
    return false;
  }
}

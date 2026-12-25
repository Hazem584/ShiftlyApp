import 'package:shiftly/core/models/pay_type.dart';

class ReportEmployee {
  const ReportEmployee(
    this.id,
    this.name, {
    this.payType = PayType.monthly,
    this.monthlySalary,
    this.configuredDailyRate,
    this.weeklySalary,
    this.weeklyWorkDays = 6,
    this.standardShiftHours = 8,
    this.hourlyRate,
    this.payrollWorkDays = 26,
  });

  final String id, name;
  final PayType payType;
  final double? monthlySalary, configuredDailyRate, weeklySalary, hourlyRate;
  final int weeklyWorkDays, payrollWorkDays;
  final double standardShiftHours;

  double get dailyRate =>
      computeEmployeeDailyRate(
        payType: payType,
        monthlySalary: monthlySalary,
        configuredDailyRate: configuredDailyRate,
        weeklySalary: weeklySalary,
        weeklyWorkDays: weeklyWorkDays,
        payrollWorkDays: payrollWorkDays,
      ) ??
      0;
}

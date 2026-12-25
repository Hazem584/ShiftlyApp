import 'package:equatable/equatable.dart';
import 'package:shiftly/core/models/pay_type.dart';
import 'package:shiftly/features/dashboard/domain/entities/employee_dashboard_summary_parser.dart';

class EmployeeDashboardSummary extends Equatable {
  const EmployeeDashboardSummary({
    required this.pendingLeaveRequests,
    required this.approvedLeaveRequests,
    required this.unreadNotifications,
    this.currency = 'EGP',
    this.latePolicyMode = 'OVERTIME_ONLY',
    this.payType = PayType.monthly,
    this.monthlySalary,
    this.dailyRate = 0,
    this.weeklySalary,
    this.weeklyWorkDays = 6,
    this.standardShiftHours = 8,
    this.hourlyRate = 0,
    this.payrollWorkDays = 26,
    this.workedDaysMonth = 0,
    this.projectedMonthlyPay = 0,
    this.workedMinutesMonth = 0,
    this.lateCountMonth = 0,
    this.lateMinutesMonth = 0,
    this.overtimeMinutesMonth = 0,
    this.absentDaysMonth = 0,
    this.basePayMonth = 0,
    this.absenceDeductionMonth = 0,
    this.lateDeductionMonth = 0,
    this.advancesMonth = 0,
    this.bonusesMonth = 0,
    this.penaltiesMonth = 0,
    this.pendingAdvancesCount = 0,
    this.deductionsMonth = 0,
    this.overtimePayMonth = 0,
    this.netPayMonth = 0,
    this.punctualityRateMonth = 0,
    this.onTimeCountMonth = 0,
    this.totalCheckInsMonth = 0,
  });

  final int pendingLeaveRequests, approvedLeaveRequests, unreadNotifications;
  final String currency, latePolicyMode;
  final PayType payType;
  final double? monthlySalary, weeklySalary;
  final double dailyRate, standardShiftHours, hourlyRate, projectedMonthlyPay;
  final int weeklyWorkDays, payrollWorkDays, workedDaysMonth;
  final int workedMinutesMonth, lateCountMonth, lateMinutesMonth;
  final int overtimeMinutesMonth, absentDaysMonth, pendingAdvancesCount;
  final double basePayMonth, absenceDeductionMonth, lateDeductionMonth;
  final double advancesMonth, bonusesMonth, penaltiesMonth;
  final double deductionsMonth, overtimePayMonth, netPayMonth;
  final int punctualityRateMonth, onTimeCountMonth, totalCheckInsMonth;

  double get effectiveDailyRate => dailyRate > 0
      ? dailyRate
      : (monthlySalary != null && payrollWorkDays > 0
            ? monthlySalary! / payrollWorkDays
            : 0);

  factory EmployeeDashboardSummary.fromJson(Map<String, Object?> json) =>
      parseEmployeeDashboardSummary(json);

  @override
  List<Object?> get props => [
    pendingLeaveRequests,
    approvedLeaveRequests,
    unreadNotifications,
    currency,
    latePolicyMode,
    payType,
    monthlySalary,
    dailyRate,
    weeklySalary,
    weeklyWorkDays,
    standardShiftHours,
    hourlyRate,
    payrollWorkDays,
    workedDaysMonth,
    projectedMonthlyPay,
    workedMinutesMonth,
    lateCountMonth,
    lateMinutesMonth,
    overtimeMinutesMonth,
    absentDaysMonth,
    basePayMonth,
    absenceDeductionMonth,
    lateDeductionMonth,
    advancesMonth,
    bonusesMonth,
    penaltiesMonth,
    pendingAdvancesCount,
    deductionsMonth,
    overtimePayMonth,
    netPayMonth,
    punctualityRateMonth,
    onTimeCountMonth,
    totalCheckInsMonth,
  ];
}

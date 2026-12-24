import 'package:equatable/equatable.dart';

import 'pay_summary_parser.dart';

class EmployeeDashboardSummary extends Equatable {
  const EmployeeDashboardSummary({
    required this.pendingLeaveRequests,
    required this.approvedLeaveRequests,
    required this.unreadNotifications,
    this.currency = 'EGP',
    this.latePolicyMode = 'OVERTIME_ONLY',
    this.monthlySalary,
    this.hourlyRate = 0,
    this.payrollWorkDays = 26,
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
    this.earned,
    this.projected,
    this.netPayMonth = 0,
    this.punctualityRateMonth = 0,
    this.onTimeCountMonth = 0,
    this.totalCheckInsMonth = 0,
  });

  final int pendingLeaveRequests;
  final int approvedLeaveRequests;
  final int unreadNotifications;
  final String currency;
  final String latePolicyMode;
  final double? monthlySalary, earned, projected;
  final double hourlyRate;
  final int payrollWorkDays;
  final int workedMinutesMonth;
  final int lateCountMonth;
  final int lateMinutesMonth;
  final int overtimeMinutesMonth;
  final int absentDaysMonth;
  final double basePayMonth;
  final double absenceDeductionMonth;
  final double lateDeductionMonth;
  final double advancesMonth;
  final double bonusesMonth;
  final double penaltiesMonth;
  final int pendingAdvancesCount;
  final double deductionsMonth;
  final double overtimePayMonth;
  final double netPayMonth;
  final int punctualityRateMonth;
  final int onTimeCountMonth;
  final int totalCheckInsMonth;

  factory EmployeeDashboardSummary.fromJson(Map<String, Object?> json) =>
      parsePaySummary(json);
  @override
  List<Object?> get props => [
    pendingLeaveRequests,
    approvedLeaveRequests,
    unreadNotifications,
    currency,
    latePolicyMode,
    monthlySalary,
    hourlyRate,
    payrollWorkDays,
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
    earned,
    projected,
    punctualityRateMonth,
    onTimeCountMonth,
    totalCheckInsMonth,
  ];
}

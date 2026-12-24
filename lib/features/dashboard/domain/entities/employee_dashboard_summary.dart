import 'package:equatable/equatable.dart';
import 'package:shiftly/core/serialization/api_model_parser.dart';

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
  final double? monthlySalary;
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

  factory EmployeeDashboardSummary.fromJson(
    Map<String, Object?> json,
  ) => EmployeeDashboardSummary(
    pendingLeaveRequests: ApiModelParser.integer(json, 'pendingLeaveRequests'),
    approvedLeaveRequests: ApiModelParser.integer(
      json,
      'approvedLeaveRequests',
    ),
    unreadNotifications: ApiModelParser.integer(json, 'unreadNotifications'),
    currency: ApiModelParser.optionalString(json['currency']) ?? 'EGP',
    latePolicyMode:
        ApiModelParser.optionalString(json['latePolicyMode']) ??
        'OVERTIME_ONLY',
    monthlySalary: (json['monthlySalary'] as num?)?.toDouble(),
    hourlyRate: (json['hourlyRate'] as num?)?.toDouble() ?? 0,
    payrollWorkDays:
        ApiModelParser.optionalInteger(json['payrollWorkDays']) ?? 26,
    workedMinutesMonth:
        ApiModelParser.optionalInteger(json['workedMinutesMonth']) ?? 0,
    lateCountMonth: ApiModelParser.optionalInteger(json['lateCountMonth']) ?? 0,
    lateMinutesMonth:
        ApiModelParser.optionalInteger(json['lateMinutesMonth']) ?? 0,
    overtimeMinutesMonth:
        ApiModelParser.optionalInteger(json['overtimeMinutesMonth']) ?? 0,
    absentDaysMonth:
        ApiModelParser.optionalInteger(json['absentDaysMonth']) ?? 0,
    basePayMonth: (json['basePayMonth'] as num?)?.toDouble() ?? 0,
    absenceDeductionMonth:
        (json['absenceDeductionMonth'] as num?)?.toDouble() ?? 0,
    lateDeductionMonth: (json['lateDeductionMonth'] as num?)?.toDouble() ?? 0,
    advancesMonth: (json['advancesMonth'] as num?)?.toDouble() ?? 0,
    bonusesMonth: (json['bonusesMonth'] as num?)?.toDouble() ?? 0,
    penaltiesMonth: (json['penaltiesMonth'] as num?)?.toDouble() ?? 0,
    pendingAdvancesCount:
        ApiModelParser.optionalInteger(json['pendingAdvancesCount']) ?? 0,
    deductionsMonth: (json['deductionsMonth'] as num?)?.toDouble() ?? 0,
    overtimePayMonth: (json['overtimePayMonth'] as num?)?.toDouble() ?? 0,
    netPayMonth: (json['netPayMonth'] as num?)?.toDouble() ?? 0,
    punctualityRateMonth:
        ApiModelParser.optionalInteger(json['punctualityRateMonth']) ?? 0,
    onTimeCountMonth:
        ApiModelParser.optionalInteger(json['onTimeCountMonth']) ?? 0,
    totalCheckInsMonth:
        ApiModelParser.optionalInteger(json['totalCheckInsMonth']) ?? 0,
  );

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
    punctualityRateMonth,
    onTimeCountMonth,
    totalCheckInsMonth,
  ];
}

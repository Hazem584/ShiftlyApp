import 'package:shiftly/core/serialization/api_model_parser.dart';

import 'employee_dashboard_summary.dart';

EmployeeDashboardSummary parsePaySummary(
  Map<String, Object?> json,
) => EmployeeDashboardSummary(
  pendingLeaveRequests: ApiModelParser.integer(json, 'pendingLeaveRequests'),
  approvedLeaveRequests: ApiModelParser.integer(json, 'approvedLeaveRequests'),
  unreadNotifications: ApiModelParser.integer(json, 'unreadNotifications'),
  currency: ApiModelParser.optionalString(json['currency']) ?? 'EGP',
  latePolicyMode:
      ApiModelParser.optionalString(json['latePolicyMode']) ?? 'OVERTIME_ONLY',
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
  absentDaysMonth: ApiModelParser.optionalInteger(json['absentDaysMonth']) ?? 0,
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
  earned: (json['earned'] as num?)?.toDouble(),
  projected: (json['projected'] as num?)?.toDouble(),
  netPayMonth: (json['netPayMonth'] as num?)?.toDouble() ?? 0,
  punctualityRateMonth:
      ApiModelParser.optionalInteger(json['punctualityRateMonth']) ?? 0,
  onTimeCountMonth:
      ApiModelParser.optionalInteger(json['onTimeCountMonth']) ?? 0,
  totalCheckInsMonth:
      ApiModelParser.optionalInteger(json['totalCheckInsMonth']) ?? 0,
);

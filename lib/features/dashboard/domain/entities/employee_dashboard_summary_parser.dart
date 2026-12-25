import 'package:shiftly/core/models/pay_type.dart';
import 'package:shiftly/core/serialization/api_model_parser.dart';
import 'package:shiftly/features/dashboard/domain/entities/employee_dashboard_summary.dart';

double _d(Map<String, Object?> json, String key) =>
    (json[key] as num?)?.toDouble() ?? 0;

int _i(Map<String, Object?> json, String key, [int fallback = 0]) =>
    ApiModelParser.optionalInteger(json[key]) ?? fallback;

EmployeeDashboardSummary parseEmployeeDashboardSummary(
  Map<String, Object?> json,
) => EmployeeDashboardSummary(
  pendingLeaveRequests: ApiModelParser.integer(json, 'pendingLeaveRequests'),
  approvedLeaveRequests: ApiModelParser.integer(json, 'approvedLeaveRequests'),
  unreadNotifications: ApiModelParser.integer(json, 'unreadNotifications'),
  currency: ApiModelParser.optionalString(json['currency']) ?? 'EGP',
  latePolicyMode:
      ApiModelParser.optionalString(json['latePolicyMode']) ?? 'OVERTIME_ONLY',
  payType: parsePayType(json['payType']),
  monthlySalary: (json['monthlySalary'] as num?)?.toDouble(),
  dailyRate: _d(json, 'dailyRate'),
  weeklySalary: (json['weeklySalary'] as num?)?.toDouble(),
  weeklyWorkDays: _i(json, 'weeklyWorkDays', 6),
  standardShiftHours: (json['standardShiftHours'] as num?)?.toDouble() ?? 8,
  hourlyRate: _d(json, 'hourlyRate'),
  payrollWorkDays: _i(json, 'payrollWorkDays', 26),
  workedDaysMonth: _i(json, 'workedDaysMonth'),
  projectedMonthlyPay: _d(json, 'projectedMonthlyPay'),
  workedMinutesMonth: _i(json, 'workedMinutesMonth'),
  lateCountMonth: _i(json, 'lateCountMonth'),
  lateMinutesMonth: _i(json, 'lateMinutesMonth'),
  overtimeMinutesMonth: _i(json, 'overtimeMinutesMonth'),
  absentDaysMonth: _i(json, 'absentDaysMonth'),
  basePayMonth: _d(json, 'basePayMonth'),
  absenceDeductionMonth: _d(json, 'absenceDeductionMonth'),
  lateDeductionMonth: _d(json, 'lateDeductionMonth'),
  advancesMonth: _d(json, 'advancesMonth'),
  bonusesMonth: _d(json, 'bonusesMonth'),
  penaltiesMonth: _d(json, 'penaltiesMonth'),
  pendingAdvancesCount: _i(json, 'pendingAdvancesCount'),
  deductionsMonth: _d(json, 'deductionsMonth'),
  overtimePayMonth: _d(json, 'overtimePayMonth'),
  netPayMonth: _d(json, 'netPayMonth'),
  punctualityRateMonth: _i(json, 'punctualityRateMonth'),
  onTimeCountMonth: _i(json, 'onTimeCountMonth'),
  totalCheckInsMonth: _i(json, 'totalCheckInsMonth'),
);

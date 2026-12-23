import 'package:equatable/equatable.dart';
import 'package:shiftly/core/serialization/api_model_parser.dart';
import 'package:shiftly/features/dashboard/domain/entities/top_punctual_employee.dart';

class ManagerDashboardSummary extends Equatable {
  const ManagerDashboardSummary({
    required this.totalEmployees,
    required this.scheduledToday,
    required this.clockedInNow,
    required this.completedToday,
    required this.lateToday,
    required this.missedToday,
    required this.onApprovedLeave,
    required this.pendingLeaveRequests,
    required this.unreadNotifications,
    this.workLocationsCount = 0,
    this.shiftTemplatesCount = 0,
    this.punctualityRateMonth = 0,
    this.lateCountMonth = 0,
    this.totalCheckInsMonth = 0,
    this.topPunctualEmployee,
  });

  final int totalEmployees;
  final int scheduledToday;
  final int clockedInNow;
  final int completedToday;
  final int lateToday;
  final int missedToday;
  final int onApprovedLeave;
  final int pendingLeaveRequests;
  final int unreadNotifications;
  final int workLocationsCount;
  final int shiftTemplatesCount;
  final int punctualityRateMonth;
  final int lateCountMonth;
  final int totalCheckInsMonth;
  final TopPunctualEmployee? topPunctualEmployee;

  factory ManagerDashboardSummary.fromJson(
    Map<String, Object?> json,
  ) => ManagerDashboardSummary(
    totalEmployees: ApiModelParser.integer(json, 'totalEmployees'),
    scheduledToday: ApiModelParser.integer(json, 'scheduledToday'),
    clockedInNow: ApiModelParser.integer(json, 'clockedInNow'),
    completedToday: ApiModelParser.integer(json, 'completedToday'),
    lateToday: ApiModelParser.integer(json, 'lateToday'),
    missedToday: ApiModelParser.integer(json, 'missedToday'),
    onApprovedLeave: ApiModelParser.integer(json, 'onApprovedLeave'),
    pendingLeaveRequests: ApiModelParser.integer(json, 'pendingLeaveRequests'),
    unreadNotifications: ApiModelParser.integer(json, 'unreadNotifications'),
    workLocationsCount:
        ApiModelParser.optionalInteger(json['workLocationsCount']) ?? 0,
    shiftTemplatesCount:
        ApiModelParser.optionalInteger(json['shiftTemplatesCount']) ?? 0,
    punctualityRateMonth:
        ApiModelParser.optionalInteger(json['punctualityRateMonth']) ?? 0,
    lateCountMonth: ApiModelParser.optionalInteger(json['lateCountMonth']) ?? 0,
    totalCheckInsMonth:
        ApiModelParser.optionalInteger(json['totalCheckInsMonth']) ?? 0,
    topPunctualEmployee: TopPunctualEmployee.tryParse(
      json['topPunctualEmployee'],
    ),
  );

  @override
  List<Object?> get props => [
    totalEmployees,
    scheduledToday,
    clockedInNow,
    completedToday,
    lateToday,
    missedToday,
    onApprovedLeave,
    pendingLeaveRequests,
    unreadNotifications,
    workLocationsCount,
    shiftTemplatesCount,
    punctualityRateMonth,
    lateCountMonth,
    totalCheckInsMonth,
    topPunctualEmployee,
  ];
}

import 'package:equatable/equatable.dart';
import 'package:shiftly/core/models/attendance_status.dart';
import 'package:shiftly/core/models/employee_role.dart';
import 'package:shiftly/core/models/employment_status.dart';
import 'package:shiftly/core/models/pay_type.dart';
import 'package:shiftly/core/models/shift.dart';
import 'package:shiftly/core/models/work_location.dart';

import 'employee_equality.dart';

export 'package:shiftly/core/models/attendance_status.dart';
export 'package:shiftly/core/models/employee_role.dart';
export 'package:shiftly/core/models/employment_status.dart';
export 'package:shiftly/core/models/pay_type.dart';

class Employee extends Equatable {
  const Employee({
    required this.id,
    required this.fullName,
    required this.phone,
    required this.email,
    required this.jobTitle,
    required this.location,
    required this.shift,
    required this.startDate,
    required this.employmentStatus,
    this.attendanceStatus = AttendanceStatus.notStarted,
    this.profileId = '',
    this.avatarUrl,
    this.today,
    this.role = EmployeeRole.employee,
    this.payType = PayType.monthly,
    this.monthlySalary,
    this.configuredDailyRate,
    this.weeklySalary,
    this.weeklyWorkDays = 6,
    this.standardShiftHours = 8,
    this.hourlyRate,
    this.payrollWorkDays = 26,
    this.hasTrustedDevice = false,
    this.trustedDeviceName,
    this.trustedDeviceBoundAt,
    this.fieldTrackingEnabled = false,
    this.createdAt,
    this.updatedAt,
  });

  final ({DateTime? start, DateTime? end, bool paused, String status})? today;
  final String id;
  final String? fullName, phone, email, jobTitle, avatarUrl;
  final WorkLocation? location;
  final Shift? shift;
  final DateTime? startDate, createdAt, updatedAt;
  final EmploymentStatus employmentStatus;
  final AttendanceStatus attendanceStatus;
  final String profileId;
  final EmployeeRole role;
  final PayType payType;
  final double? monthlySalary, configuredDailyRate, weeklySalary, hourlyRate;
  final int weeklyWorkDays, payrollWorkDays;
  final double standardShiftHours;
  final bool hasTrustedDevice;
  final String? trustedDeviceName;
  final DateTime? trustedDeviceBoundAt;
  final bool fieldTrackingEnabled;

  double? get dailyRate => computeEmployeeDailyRate(
    payType: payType,
    monthlySalary: monthlySalary,
    configuredDailyRate: configuredDailyRate,
    weeklySalary: weeklySalary,
    weeklyWorkDays: weeklyWorkDays,
    payrollWorkDays: payrollWorkDays,
  );

  double effectiveHourlyRate([int standardHours = 176]) =>
      hourlyRate ??
      (dailyRate != null && standardShiftHours > 0
          ? dailyRate! / standardShiftHours
          : (monthlySalary != null && standardHours > 0
                ? monthlySalary! / standardHours
                : 0));

  String get displayName => fullName ?? 'Unnamed employee';
  String get displayEmail => email ?? 'Not provided';
  String get displayPhone => phone ?? 'Not provided';
  String get displayJobTitle => jobTitle ?? 'No job title';

  String get initials {
    final parts = displayName.trim().split(RegExp(r'\s+'));
    return parts
        .where((s) => s.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();
  }

  @override
  List<Object?> get props => employeeValues(this);
}

import 'package:flutter/material.dart';
import 'package:shiftly/features/employees/domain/repositories/employee_repository.dart';

List<(EmployeeAttendanceFilter, String, int, IconData, Color)>
employeeSummaryItems(EmployeeTeamSummary summary, ColorScheme colors) => [
  (
    EmployeeAttendanceFilter.present,
    'Present',
    summary.present,
    Icons.check_circle_outline_rounded,
    colors.brightness == Brightness.dark
        ? const Color(0xFF6EE7B7)
        : const Color(0xFF086249),
  ),
  (
    EmployeeAttendanceFilter.late,
    'Late',
    summary.late,
    Icons.schedule_rounded,
    colors.brightness == Brightness.dark
        ? const Color(0xFFFFCC83)
        : const Color(0xFF864000),
  ),
  (
    EmployeeAttendanceFilter.absent,
    'Absent',
    summary.absent,
    Icons.person_off_outlined,
    colors.error,
  ),
];

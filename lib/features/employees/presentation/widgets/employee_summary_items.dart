import 'package:flutter/material.dart';
import 'package:shiftly/features/employees/domain/repositories/employee_repository.dart';

List<(EmployeeAttendanceFilter, String, int, IconData, Color)>
employeeSummaryItems(EmployeeTeamSummary summary, ColorScheme colors) => [
  (
    EmployeeAttendanceFilter.present,
    'Present',
    summary.present,
    Icons.check_circle_outline_rounded,
    const Color(0xFF34D399),
  ),
  (
    EmployeeAttendanceFilter.late,
    'Late',
    summary.late,
    Icons.schedule_rounded,
    const Color(0xFFF59E0B),
  ),
  (
    EmployeeAttendanceFilter.absent,
    'Absent',
    summary.absent,
    Icons.person_off_outlined,
    colors.error,
  ),
];

import 'package:flutter/material.dart';
import 'package:shiftly/features/attendance/domain/repositories/attendance_controls_repository.dart';
import 'package:shiftly/features/employees/domain/repositories/employee_repository.dart';
import 'package:shiftly/features/team_work/domain/team_work_repository.dart';

import 'calendar_day_employee_action_dialog_state.dart';

class CalendarDayEmployeeActionDialog extends StatefulWidget {
  const CalendarDayEmployeeActionDialog({
    required this.workspaceId,
    required this.date,
    required this.controlsRepository,
    required this.employeeRepository,
    this.timezone = 'Africa/Cairo',
    this.teamWorkRepository,
    super.key,
  });

  final String workspaceId;
  final DateTime date;
  final String timezone;
  final AttendanceControlsRepository controlsRepository;
  final EmployeeRepository employeeRepository;
  final TeamWorkRepository? teamWorkRepository;

  @override
  State<CalendarDayEmployeeActionDialog> createState() =>
      CalendarDayEmployeeActionDialogState();
}

import 'package:flutter/material.dart';
import 'package:shiftly/features/attendance/domain/repositories/attendance_controls_repository.dart';
import 'package:shiftly/features/employees/domain/repositories/employee_repository.dart';

import 'calendar_day_employee_action_dialog_state.dart';

class CalendarDayEmployeeActionDialog extends StatefulWidget {
  const CalendarDayEmployeeActionDialog({
    required this.workspaceId,
    required this.date,
    required this.controlsRepository,
    required this.employeeRepository,
    super.key,
  });

  final String workspaceId;
  final DateTime date;
  final AttendanceControlsRepository controlsRepository;
  final EmployeeRepository employeeRepository;

  @override
  State<CalendarDayEmployeeActionDialog> createState() =>
      CalendarDayEmployeeActionDialogState();
}

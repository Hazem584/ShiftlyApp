import 'package:flutter/material.dart';
import 'package:shiftly/features/attendance/domain/repositories/attendance_calendar_repository.dart';
import 'package:shiftly/features/team_work/domain/team_work_repository.dart';

import 'edit_attendance_day_dialog_state.dart';

class EditAttendanceDayDialog extends StatefulWidget {
  const EditAttendanceDayDialog({
    required this.entry,
    required this.date,
    required this.workspaceId,
    required this.timezone,
    required this.manager,
    required this.repository,
    super.key,
  });
  final AttendanceCalendarEntry entry;
  final DateTime date;
  final String workspaceId, timezone;
  final bool manager;
  final TeamWorkRepository repository;
  @override
  State<EditAttendanceDayDialog> createState() =>
      EditAttendanceDayDialogState();
}

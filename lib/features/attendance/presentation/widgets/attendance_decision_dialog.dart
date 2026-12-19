import 'package:flutter/material.dart';
import 'package:shiftly/features/attendance/domain/entities/attendance_calendar_entry.dart';
import 'package:shiftly/features/attendance/domain/repositories/attendance_controls_repository.dart';

import 'attendance_decision_dialog_state.dart';

export 'attendance_decision_dialog_helpers.dart' show attendanceDecisionLabel;

class AttendanceDecisionDialog extends StatefulWidget {
  const AttendanceDecisionDialog({
    required this.repository,
    required this.workspaceId,
    required this.year,
    required this.month,
    required this.revision,
    this.entry,
    this.date,
    this.closeMonth = false,
    super.key,
  });
  final AttendanceControlsRepository repository;
  final String workspaceId;
  final int year, month, revision;
  final AttendanceCalendarEntry? entry;
  final DateTime? date;
  final bool closeMonth;
  @override
  State<AttendanceDecisionDialog> createState() =>
      AttendanceDecisionDialogState();
}

import 'package:flutter/material.dart';
import 'package:shiftly/core/error/api_exception.dart';
import 'package:shiftly/features/attendance/domain/entities/calendar_attendance_status.dart';
import 'package:shiftly/features/attendance/presentation/widgets/attendance_decision_dialog_helpers.dart';
import 'package:shiftly/features/team_work/presentation/dialogs/edit_attendance_day_submit.dart';

import 'attendance_decision_dialog.dart';
import 'record_missing_attendance.dart';

abstract class AttendanceDecisionDialogActions
    extends State<AttendanceDecisionDialog> {
  final form = GlobalKey<FormState>();
  final reason = TextEditingController();
  late final _fb = defaultAttendanceRange(widget.date ?? DateTime.now());
  late DateTime start = _fb.start, end = _fb.end;
  String status = 'AUTO';
  String? error;
  bool saving = false;
  bool get needsTimes =>
      widget.entry != null &&
      widget.entry!.attendance == null &&
      (status == 'PRESENT' || status == 'LATE');

  @override
  void initState() {
    super.initState();
    final entry = widget.entry;
    if (entry?.decisionReason != null) {
      status = entry!.status == CalendarAttendanceStatus.weekOff
          ? 'WEEK_OFF'
          : entry.status.name.toUpperCase();
    }
  }

  @override
  void dispose() {
    reason.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (!form.currentState!.validate() || saving) return;
    if (needsTimes) {
      final pe = validateCompletedAttendancePeriod(start, end);
      if (pe != null) return setState(() => error = pe);
    }
    setState(() => (saving = true, error = null));
    final reasonText = reason.text.trim().isEmpty
        ? 'Updated by manager'
        : reason.text.trim();
    try {
      if (needsTimes) {
        await recordMissingAttendance(widget, start, end, reasonText);
      }
      await performAttendanceDecisionSave(
        repository: widget.repository,
        workspaceId: widget.workspaceId,
        year: widget.year,
        month: widget.month,
        revision: widget.revision,
        closeMonth: widget.closeMonth,
        entry: widget.entry,
        date: widget.date,
        status: status,
        reason: reasonText,
      );
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(
        () => (
          saving = false,
          error = e is ApiException
              ? e.message
              : 'Could not save attendance decision. Refresh and try again.',
        ),
      );
    }
  }
}

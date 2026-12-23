import 'package:flutter/material.dart';
import 'package:shiftly/core/error/api_error_parser.dart';

import 'edit_attendance_day_dialog.dart';
import 'edit_attendance_day_submit.dart';

abstract class EditAttendanceDayDialogActions
    extends State<EditAttendanceDayDialog> {
  final form = GlobalKey<FormState>();
  final reason = TextEditingController();
  late final overtime = TextEditingController(
    text: widget.entry.attendance?.overtimeOverrideMinutes?.toString(),
  );
  late final _fb = defaultAttendanceRange(widget.date);
  late DateTime start =
      widget.entry.attendance?.clockInAt ??
      widget.entry.shift?.startsAt ??
      _fb.start;
  late DateTime end =
      widget.entry.attendance?.clockOutAt ??
      widget.entry.shift?.endsAt ??
      _fb.end;
  String kind = 'FORGOT_TO_RECORD';
  bool busy = false;
  String? error;
  @override
  void dispose() {
    reason.dispose();
    overtime.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (busy || !form.currentState!.validate()) return;
    final periodError = validateCompletedAttendancePeriod(start, end);
    if (periodError != null) return setState(() => error = periodError);
    setState(() => (busy = true, error = null));
    try {
      await submitAttendanceDayEdit(
        repository: widget.repository,
        workspaceId: widget.workspaceId,
        manager: widget.manager,
        entry: widget.entry,
        date: widget.date,
        reasonKind: kind,
        start: start,
        end: end,
        reason: reason.text,
        overtimeOverrideMinutes: int.tryParse(overtime.text),
      );
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (mounted) {
        setState(
          () =>
              (busy = false, this.error = ApiErrorParser.parse(error).message),
        );
      }
    }
  }
}

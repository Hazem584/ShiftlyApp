import 'package:flutter/material.dart';
import 'package:shiftly/core/error/api_error_parser.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/employee_experience/presentation/employee_form_surface.dart';
import 'package:shiftly/features/team_work/domain/attendance_overtime_preview.dart';
import 'package:shiftly/features/team_work/presentation/widgets/edit_attendance_day_form.dart';
import 'package:shiftly/features/team_work/presentation/widgets/manager_overtime_adjuster.dart';

import 'attendance_day_editor_actions.dart';
import 'edit_attendance_day_dialog.dart';
import 'edit_attendance_day_submit.dart';

class EditAttendanceDayDialogState extends State<EditAttendanceDayDialog> {
  final _form = GlobalKey<FormState>();
  final _reason = TextEditingController();
  late final _overtime = TextEditingController(text: widget.entry.attendance?.overtimeOverrideMinutes?.toString());
  late final _fb = defaultAttendanceRange(widget.date);
  late DateTime _start =
      widget.entry.attendance?.clockInAt ?? widget.entry.shift?.startsAt ?? _fb.start;
  late DateTime _end =
      widget.entry.attendance?.clockOutAt ?? widget.entry.shift?.endsAt ?? _fb.end;
  String _kind = 'FORGOT_TO_RECORD';
  bool _busy = false;
  String? _error;
  @override
  void dispose() {
    _reason.dispose();
    _overtime.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy || !_form.currentState!.validate()) return;
    final periodError = validateCompletedAttendancePeriod(_start, _end);
    if (periodError != null) return setState(() => _error = periodError);
    setState(() => (_busy = true, _error = null));
    try {
      await submitAttendanceDayEdit(
        repository: widget.repository,
        workspaceId: widget.workspaceId,
        manager: widget.manager,
        entry: widget.entry,
        date: widget.date,
        reasonKind: _kind,
        start: _start,
        end: _end,
        reason: _reason.text,
        overtimeOverrideMinutes: int.tryParse(_overtime.text),
      );
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (mounted) {
        setState(
          () => (_busy = false, _error = ApiErrorParser.parse(error).message),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_busy,
    child: EmployeeFormSurface(
      title: Text(
        context.tr(
          widget.manager ? 'Edit attendance' : 'Request attendance correction',
        ),
      ),
      scrollable: true,
      content: EditAttendanceDayForm(
        formKey: _form,
        employeeName: widget.entry.employee.displayName,
        manager: widget.manager,
        kind: _kind,
        start: _start,
        end: _end,
        overtime: ManagerOvertimeAdjuster(
          preview: previewAttendanceOvertime(widget.entry, _start, _end),
          busy: _busy,
          manager: widget.manager,
          controller: _overtime,
        ),
        timezone: widget.timezone,
        busy: _busy,
        reasonController: _reason,
        error: _error,
        onKindChanged: (value) => setState(() => _kind = value),
        onStartChanged: (value) => setState(() => _start = value),
        onEndChanged: (value) => setState(() => _end = value),
      ),
      actions: attendanceDayEditorActions(
        context,
        busy: _busy,
        manager: widget.manager,
        onSave: _save,
      ),
    ),
  );
}

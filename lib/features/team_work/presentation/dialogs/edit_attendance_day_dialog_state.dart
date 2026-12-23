import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/employee_experience/presentation/employee_form_surface.dart';
import 'package:shiftly/features/team_work/domain/attendance_overtime_preview.dart';
import 'package:shiftly/features/team_work/presentation/widgets/edit_attendance_day_form.dart';
import 'package:shiftly/features/team_work/presentation/widgets/manager_overtime_adjuster.dart';

import 'attendance_day_editor_actions.dart';
import 'edit_attendance_day_dialog_actions.dart';

class EditAttendanceDayDialogState extends EditAttendanceDayDialogActions {
  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !busy,
    child: EmployeeFormSurface(
      title: Text(
        context.tr(
          widget.manager ? 'Edit attendance' : 'Request attendance correction',
        ),
      ),
      scrollable: true,
      content: EditAttendanceDayForm(
        formKey: form,
        employeeName: widget.entry.employee.displayName,
        manager: widget.manager,
        kind: kind,
        start: start,
        end: end,
        overtime: ManagerOvertimeAdjuster(
          preview: previewAttendanceOvertime(widget.entry, start, end),
          busy: busy,
          manager: widget.manager,
          controller: overtime,
        ),
        timezone: widget.timezone,
        busy: busy,
        reasonController: reason,
        error: error,
        onKindChanged: (value) => setState(() => kind = value),
        onStartChanged: (value) => setState(() => start = value),
        onEndChanged: (value) => setState(() => end = value),
      ),
      actions: attendanceDayEditorActions(
        context,
        busy: busy,
        manager: widget.manager,
        onSave: save,
      ),
    ),
  );
}

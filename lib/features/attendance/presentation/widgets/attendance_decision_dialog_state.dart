import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/attendance/presentation/widgets/attendance_decision_dialog_helpers.dart';
import 'package:shiftly/features/manager_experience/presentation/manager_dialog.dart';
import 'package:shiftly/features/team_work/presentation/widgets/attendance_period_fields.dart';

import 'attendance_decision_dialog_actions.dart';

class AttendanceDecisionDialogState extends AttendanceDecisionDialogActions {
  @override
  Widget build(BuildContext context) {
    final title = widget.entry != null
        ? 'Change attendance status'
        : widget.closeMonth
        ? 'Approve and close month'
        : 'Reopen attendance month';
    final tz = widget.entry?.attendance?.workspaceTimezone ?? 'Africa/Cairo';
    return ManagerDialog(
      title: Text(context.tr(title)),
      content: SingleChildScrollView(
        child: Form(
          key: form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ...buildAttendanceDecisionContent(
                context: context,
                entry: widget.entry,
                date: widget.date,
                year: widget.year,
                month: widget.month,
                closeMonth: widget.closeMonth,
                status: status,
                saving: saving,
                onStatusChanged: (s) => setState(() => status = s!),
                reasonController: reason,
                error: error,
              ),
              if (needsTimes) ...[
                const SizedBox(height: 12),
                AttendancePeriodFields(
                  start: start,
                  end: end,
                  timezone: tz,
                  busy: saving,
                  onStart: (v) => setState(() => start = v),
                  onEnd: (v) => setState(() => end = v),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: saving ? null : () => Navigator.pop(context),
          child: Text(context.tr('Cancel')),
        ),
        FilledButton(
          onPressed: saving ? null : save,
          child: Text(context.tr(saving ? 'Saving…' : 'Save decision')),
        ),
      ],
    );
  }
}

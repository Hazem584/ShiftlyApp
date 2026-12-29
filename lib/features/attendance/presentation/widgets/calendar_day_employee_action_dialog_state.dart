import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/utils/workspace_time.dart';
import 'package:shiftly/core/widgets/app_content_loading.dart';
import 'package:shiftly/features/manager_experience/presentation/manager_dialog.dart';
import 'package:shiftly/features/team_work/presentation/widgets/attendance_period_fields.dart';

import 'calendar_day_employee_action_dialog_actions.dart';
import 'calendar_day_selectors.dart';

class CalendarDayEmployeeActionDialogState
    extends CalendarDayEmployeeActionDialogActions {
  @override
  Widget build(BuildContext context) => ManagerDialog(
    title: Text(context.tr('Set employee day status')),
    content: loading
        ? const SizedBox(
            height: 80,
            child: AppContentLoading(compact: true, rows: 1),
          )
        : SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  WorkspaceTime.localDateKey(
                    year: widget.date.year,
                    month: widget.date.month,
                    day: widget.date.day,
                  ),
                ),
                const SizedBox(height: 12),
                ...daySelectors(
                  context,
                  employees,
                  employeeId,
                  status,
                  saving,
                  (v) => setState(() => employeeId = v),
                  (v) => setState(() => status = v ?? 'PRESENT'),
                ),
                if (needsTimes) ...[
                  const SizedBox(height: 12),
                  AttendancePeriodFields(
                    start: start,
                    end: end,
                    timezone: widget.timezone,
                    busy: saving,
                    onStart: (v) => setState(() => start = v),
                    onEnd: (v) => setState(() => end = v),
                  ),
                ],
                const SizedBox(height: 12),
                TextFormField(
                  controller: reason,
                  enabled: !saving,
                  minLines: 2,
                  maxLines: 3,
                  maxLength: 1000,
                  decoration: InputDecoration(
                    labelText: context.tr('Reason (optional)'),
                  ),
                ),
                if (error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      context.tr(error!),
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
              ],
            ),
          ),
    actions: [
      TextButton(
        onPressed: saving ? null : () => Navigator.pop(context),
        child: Text(context.tr('Cancel')),
      ),
      FilledButton(
        onPressed: saving || loading || employeeId == null ? null : save,
        child: Text(context.tr(saving ? 'Saving…' : 'Save decision')),
      ),
    ],
  );
}

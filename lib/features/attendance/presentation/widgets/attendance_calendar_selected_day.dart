import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/theme/app_theme.dart';
import 'package:shiftly/core/utils/workspace_time.dart';
import 'package:shiftly/features/attendance/domain/repositories/attendance_calendar_repository.dart';
import 'package:shiftly/features/attendance/presentation/widgets/attendance_calendar_employee_day_row.dart';
import 'package:shiftly/features/attendance/presentation/widgets/attendance_calendar_selected_day_empty.dart';
import 'package:shiftly/features/attendance/presentation/widgets/attendance_day_entry_actions.dart';

import 'attendance_calendar_day_manager_button.dart';
import 'attendance_day_breakdown.dart';

class AttendanceCalendarSelectedDay extends StatelessWidget {
  const AttendanceCalendarSelectedDay({
    required this.date,
    required this.timezone,
    required this.entries,
    this.editable = false,
    this.closed = false,
    super.key,
  });

  final DateTime? date;
  final bool editable, closed;
  final String timezone;
  final List<AttendanceCalendarEntry> entries;

  @override
  Widget build(BuildContext context) {
    if (date == null) {
      return const AttendanceCalendarSelectedDayEmpty(
        message: 'Select a date to see employee details.',
      );
    }
    final key = WorkspaceTime.localDateKey(
      year: date!.year,
      month: date!.month,
      day: date!.day,
    );
    return Card(
      key: const Key('calendar-selected-day'),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(key, style: Theme.of(context).textTheme.titleMedium),
            Text(timezone, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: AppSpacing.s),
            if (entries.isEmpty)
              Text(context.tr('No attendance events for this date.'))
            else
              for (final entry in entries) ...[
                AttendanceCalendarEmployeeDayRow(
                  entry: entry,
                  timezone: timezone,
                ),
                if (entry.attendance != null)
                  AttendanceDayBreakdown(record: entry.attendance!),
                if (entry.decisionReason != null) Text(entry.decisionReason!),
                if (editable && !closed)
                  AttendanceDayEntryActions(
                    entry: entry,
                    date: date!,
                    timezone: timezone,
                  ),
              ],
            if (editable && !closed && entries.isEmpty)
              AttendanceCalendarDayManagerButton(
                date: date!,
                timezone: timezone,
              ),
          ],
        ),
      ),
    );
  }
}

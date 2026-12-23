import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/utils/workspace_time.dart';
import 'package:shiftly/features/attendance/domain/repositories/attendance_calendar_repository.dart';
import 'package:shiftly/features/attendance/domain/repositories/leave_request_repository.dart';

String calendarEmployeeInitials(String name) => name
    .trim()
    .split(RegExp(r'\s+'))
    .where((part) => part.isNotEmpty)
    .take(2)
    .map((part) => part[0])
    .join()
    .toUpperCase();

List<String> calendarEmployeeDayDetails(
  BuildContext context,
  AttendanceCalendarEntry entry,
  String timezone,
) {
  final start = entry.shift?.startsAt ?? entry.attendance?.scheduledStartAt;
  final end = entry.shift?.endsAt ?? entry.attendance?.scheduledEndAt;
  final locale = Localizations.localeOf(context).toString();
  return <String>[
    if (entry.attendance?.templateName?.trim().isNotEmpty == true)
      entry.attendance!.templateName!,
    if (start != null && end != null)
      context.tr('Shift {start}–{end}', {
        'start': WorkspaceTime.time(start, timezone, locale: locale),
        'end': WorkspaceTime.time(end, timezone, locale: locale),
      }),
    if (entry.attendance != null)
      context.tr('In {time}', {
        'time': WorkspaceTime.time(
          entry.attendance!.clockInAt,
          timezone,
          locale: locale,
        ),
      }),
    if (entry.attendance?.clockOutAt != null)
      context.tr('Out {time}', {
        'time': WorkspaceTime.time(
          entry.attendance!.clockOutAt,
          timezone,
          locale: locale,
        ),
      }),
    if ((entry.attendance?.minutesLate ?? 0) > 0)
      context.tr('{minutes} min late', {
        'minutes': '${entry.attendance!.minutesLate}',
      }),
    if (entry.leave != null) context.tr(_leaveLabel(entry.leave!.type)),
  ];
}

String _leaveLabel(LeaveRequestType type) => switch (type) {
  LeaveRequestType.annualLeave => 'Annual leave',
  LeaveRequestType.sickLeave => 'Sick leave',
  LeaveRequestType.emergencyLeave => 'Emergency leave',
  LeaveRequestType.earlyLeave => 'Early leave',
  LeaveRequestType.other => 'Other leave',
  LeaveRequestType.unknown => 'Leave',
};

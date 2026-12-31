import 'package:flutter/material.dart';
import 'package:shiftly/features/attendance/presentation/cubit/attendance_calendar_cubit.dart';
import 'package:shiftly/features/fixed_shifts/presentation/cubit/fixed_shifts_cubit.dart';

import 'employee_schedule_header_section.dart';
import 'schedule_days.dart';

Widget scheduleHeading({
  required AttendanceCalendarState calendar,
  required FlexibleAttendanceState state,
  required DateTime month,
  required int firstDay,
  required int lastDay,
  required String timezone,
  int? selected,
  required ValueChanged<int?> select,
  VoidCallback? onToday,
  required Future<void> Function(int) onMove,
}) {
  final data = calendar.data;
  final allEntries = state.eligibility?.authorizedOccurrences ?? const [];
  return EmployeeScheduleHeaderSection(
    firstDay: firstDay,
    lastDay: lastDay,
    month: month,
    timezone: timezone,
    busy: calendar.loading || calendar.refreshing,
    selected: selected,
    onSelect: select,
    activeDays: scheduleDays(
      month,
      timezone,
      allEntries,
      data?.scheduledShifts ?? const [],
    ),
    onMove: onMove,
    onToday: onToday == null
        ? null
        : () {
            select(null);
            onToday();
          },
  );
}

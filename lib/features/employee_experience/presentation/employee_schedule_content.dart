import 'package:flutter/material.dart';
import 'package:shiftly/features/attendance/presentation/cubit/attendance_calendar_cubit.dart';
import 'package:shiftly/features/fixed_shifts/presentation/cubit/fixed_shifts_cubit.dart';

import '../domain/select_employee_schedule_week.dart';
import 'employee_ordered_schedule_tiles.dart';
import 'employee_schedule_status.dart';
import 'employee_schedule_week_header.dart';
import 'week_transition.dart';

class EmployeeScheduleContent extends StatelessWidget {
  const EmployeeScheduleContent({
    required this.calendar,
    required this.state,
    required this.timezone,
    required this.week,
    required this.onMove,
    required this.onRetry,
    this.onToday,
    super.key,
  });

  final AttendanceCalendarState calendar;
  final FlexibleAttendanceState state;
  final String timezone;
  final int week;
  final Future<void> Function(int) onMove;
  final VoidCallback onRetry;
  final VoidCallback? onToday;

  @override
  Widget build(BuildContext context) {
    final data = calendar.data;
    final allEntries = state.eligibility?.authorizedOccurrences ?? const [];
    final locale = Localizations.localeOf(context).toString();
    final month = DateTime(
      calendar.year ?? DateTime.now().year,
      calendar.month ?? DateTime.now().month,
    );
    final (firstDay, lastDay) = scheduleWeekBounds(month, week);
    final (entries, visibleShifts) = selectEmployeeScheduleWeek(
      month: month,
      firstDay: firstDay,
      lastDay: lastDay,
      timezone: timezone,
      entries: allEntries,
      shifts: data?.scheduledShifts ?? const [],
    );
    return WeekTransition(
      month: month,
      week: week,
      onMove: onMove,
      busy: calendar.loading || calendar.refreshing,
      child: KeyedSubtree(
        key: PageStorageKey((timezone, month, week)),
        child: ListView(
          key: const Key('employee-schedule'),
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(24),
          children: [
            EmployeeScheduleWeekHeader(
              firstDay: firstDay,
              lastDay: lastDay,
              month: month,
              timezone: timezone,
              busy: calendar.loading || calendar.refreshing,
              onToday: onToday,
              onMove: onMove,
            ),
            const SizedBox(height: 16),
            ...employeeScheduleStatus(
              context,
              calendar,
              state: state,
              timezone: timezone,
              onRetry: onRetry,
              hasContent: entries.isNotEmpty || visibleShifts.isNotEmpty,
            ),
            ...buildOrderedEmployeeScheduleTiles(
              context: context,
              entries: entries,
              shifts: visibleShifts,
              month: month,
              locale: locale,
              timezone: timezone,
            ),
            if (data != null &&
                entries.isEmpty &&
                visibleShifts.isEmpty &&
                !calendar.loading)
              emptySchedule(context),
          ],
        ),
      ),
    );
  }
}

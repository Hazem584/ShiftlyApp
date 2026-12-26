import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/attendance/presentation/cubit/attendance_calendar_cubit.dart';
import 'package:shiftly/features/fixed_shifts/presentation/cubit/fixed_shifts_cubit.dart';

import '../domain/select_employee_schedule_week.dart';
import 'employee_attendance_gate.dart';
import 'employee_ordered_schedule_tiles.dart';
import 'employee_schedule_header_section.dart';
import 'employee_schedule_status.dart';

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
    return ListView(
      key: const Key('employee-schedule'),
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(24),
      children: [
        EmployeeScheduleHeaderSection(
          firstDay: firstDay,
          lastDay: lastDay,
          month: month,
          timezone: timezone,
          busy: calendar.loading || calendar.refreshing,
          activeDays: {
            for (final e in entries)
              ?int.tryParse(e.operationalDate.split('-').last),
            for (final s in visibleShifts) s.startsAt.day,
          },
          onMove: onMove,
          onToday: onToday,
        ),
        const SizedBox(height: 16),
        if (!state.loading &&
            !state.refreshing &&
            (state.recovery != null ||
                state.recoveryBlocked ||
                state.legacyReviewRequired)) ...[
          EmployeeAttendanceGate(state: state, timezone: timezone),
          const SizedBox(height: 16),
        ],
        ...employeeScheduleStatus(
          context,
          calendar,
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
        if (!calendar.loading &&
            data != null &&
            visibleShifts.isEmpty &&
            entries.isEmpty)
          Text(context.tr('No scheduled shifts in this week.')),
      ],
    );
  }
}

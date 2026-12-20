import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/attendance/domain/repositories/attendance_calendar_repository.dart';

Color calendarStatusColor(CalendarAttendanceStatus status) => switch (status) {
  CalendarAttendanceStatus.present => const Color(0xFF12A150),
  CalendarAttendanceStatus.absent => const Color(0xFFE53935),
  CalendarAttendanceStatus.late => const Color(0xFFE9A900),
  CalendarAttendanceStatus.leave => const Color(0xFF5B6EF5),
  CalendarAttendanceStatus.weekOff => const Color(0xFF78909C),
};

String calendarStatusLabel(CalendarAttendanceStatus status) => switch (status) {
  CalendarAttendanceStatus.present => 'Present',
  CalendarAttendanceStatus.absent => 'Absent',
  CalendarAttendanceStatus.late => 'Late',
  CalendarAttendanceStatus.leave => 'Leave',
  CalendarAttendanceStatus.weekOff => 'Week off',
};

class AttendanceCalendarLegend extends StatelessWidget {
  const AttendanceCalendarLegend({super.key, this.entries = const []});
  final Iterable<AttendanceCalendarEntry> entries;

  @override
  Widget build(BuildContext context) {
    final totals = <CalendarAttendanceStatus, int>{};
    for (final entry in entries) {
      totals.update(entry.status, (n) => n + 1, ifAbsent: () => 1);
    }
    return Wrap(
      key: const Key('calendar-legend'),
      spacing: 10,
      runSpacing: 8,
      children: CalendarAttendanceStatus.values
          .map(
            (status) => Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: calendarStatusColor(status).withValues(alpha: .1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: calendarStatusColor(status),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      context.tr(calendarStatusLabel(status)),
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    (totals[status] ?? 0).toString(),
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                ],
              ),
            ),
          )
          .toList(growable: false),
    );
  }
}

Widget calendarStatusBar(
  Map<CalendarAttendanceStatus, int> counts,
  bool scheduled,
  Color accent,
) => SizedBox(
  height: 5,
  width: 38,
  child: ClipRRect(
    borderRadius: BorderRadius.circular(4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final status in CalendarAttendanceStatus.values)
          if (counts.containsKey(status))
            Expanded(
              flex: counts[status]!,
              child: ColoredBox(color: calendarStatusColor(status)),
            ),
        if (counts.isEmpty && scheduled)
          Expanded(child: ColoredBox(color: accent)),
      ],
    ),
  ),
);

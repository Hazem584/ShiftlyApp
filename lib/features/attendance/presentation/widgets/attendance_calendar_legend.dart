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

IconData calendarStatusIcon(CalendarAttendanceStatus status) =>
    switch (status) {
      CalendarAttendanceStatus.present => Icons.check_circle_outline_rounded,
      CalendarAttendanceStatus.absent => Icons.cancel_outlined,
      CalendarAttendanceStatus.late => Icons.schedule_rounded,
      CalendarAttendanceStatus.leave => Icons.beach_access_outlined,
      CalendarAttendanceStatus.weekOff => Icons.weekend_outlined,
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
          .map((status) {
            final color = calendarStatusColor(status);
            return MergeSemantics(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: .1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(calendarStatusIcon(status), size: 14, color: color),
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
            );
          })
          .toList(growable: false),
    );
  }
}

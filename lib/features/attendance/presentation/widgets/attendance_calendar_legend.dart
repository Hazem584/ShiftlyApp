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
  const AttendanceCalendarLegend({super.key});

  @override
  Widget build(BuildContext context) => Wrap(
    key: const Key('calendar-legend'),
    spacing: 14,
    runSpacing: 8,
    children: CalendarAttendanceStatus.values
        .map(
          (status) => Row(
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
              Text(context.tr(calendarStatusLabel(status))),
            ],
          ),
        )
        .toList(growable: false),
  );
}

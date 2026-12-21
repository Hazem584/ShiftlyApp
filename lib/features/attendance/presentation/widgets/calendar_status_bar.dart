import 'package:flutter/material.dart';
import 'package:shiftly/features/attendance/domain/repositories/attendance_calendar_repository.dart';

import 'attendance_calendar_legend.dart';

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

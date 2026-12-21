import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/attendance/domain/repositories/attendance_calendar_repository.dart';
import 'package:shiftly/features/attendance/presentation/widgets/attendance_calendar_legend.dart';

import 'calendar_status_bar.dart';

Widget buildAttendanceCalendarDayCell({
  required BuildContext context,
  required AttendanceCalendarMonth data,
  required int day,
  required DateTime date,
  required String key,
  required bool selected,
  required bool today,
  required ValueChanged<DateTime> onSelected,
}) {
  final entries = data.days[key] ?? const [];
  final colors = Theme.of(context).colorScheme;
  final counts = <CalendarAttendanceStatus, int>{};
  for (final entry in entries) {
    counts.update(entry.status, (n) => n + 1, ifAbsent: () => 1);
  }
  final labels = [
    for (final pair in counts.entries)
      '${context.tr(calendarStatusLabel(pair.key))} · ${pair.value}',
    if (counts.isEmpty && data.scheduledDates.contains(key))
      context.tr('Scheduled shift'),
  ];
  final tint = counts.length == 1
      ? calendarStatusColor(counts.keys.first)
      : colors.primary;
  final background = counts.isEmpty
      ? colors.surfaceContainerLow
      : tint.withValues(alpha: .12);
  final description = [key, ...labels].join(', ');
  return Semantics(
    selected: selected,
    button: true,
    label: description,
    child: Tooltip(
      message: description,
      excludeFromSemantics: true,
      child: InkWell(
        key: Key('calendar-day-$key'),
        onTap: () => onSelected(date),
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          decoration: BoxDecoration(
            color: selected ? colors.primary : background,
            borderRadius: BorderRadius.circular(12),
            border: today ? Border.all(color: colors.primary, width: 2) : null,
          ),
          padding: const EdgeInsets.all(4),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: FittedBox(
                  child: Text(
                    day.toString(),
                    style: TextStyle(
                      color: selected ? colors.onPrimary : colors.onSurface,
                      fontWeight: today || selected
                          ? FontWeight.w800
                          : FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 5),
              calendarStatusBar(
                counts,
                data.scheduledDates.contains(key),
                selected ? colors.onPrimary : colors.primary,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

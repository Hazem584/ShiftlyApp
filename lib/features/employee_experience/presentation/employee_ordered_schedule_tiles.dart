import 'package:flutter/material.dart';
import 'package:shiftly/core/utils/workspace_time.dart';
import 'package:shiftly/core/widgets/motion_entry.dart';
import 'package:shiftly/features/attendance/domain/entities/shift_models.dart';
import 'package:shiftly/features/fixed_shifts/domain/entities/eligible_shift_occurrence.dart';

import 'employee_schedule_tiles.dart';

List<Widget> buildOrderedEmployeeScheduleTiles({
  required BuildContext context,
  required List<EligibleShiftOccurrence> entries,
  required List<ShiftRecord> shifts,
  required DateTime month,
  required String locale,
  required String timezone,
}) {
  final orderedTiles =
      [
        for (final entry in entries)
          (
            entry.operationalDate,
            entry.scheduledStartAt,
            buildScheduleOccurrenceTiles(
              context: context,
              entries: [entry],
              month: month,
              locale: locale,
              timezone: timezone,
            ),
          ),
        for (final shift in shifts)
          (
            WorkspaceTime.dateKey(shift.startsAt, timezone),
            shift.startsAt,
            buildScheduledShiftTiles(
              context: context,
              visibleShifts: [shift],
              entries: entries,
              locale: locale,
              timezone: timezone,
            ),
          ),
      ]..sort((a, b) {
        final day = a.$1.compareTo(b.$1);
        return day == 0 ? a.$2.compareTo(b.$2) : day;
      });

  return [
    for (final (i, entry) in orderedTiles.indexed)
      for (final tile in entry.$3)
        if (tile is SizedBox)
          tile
        else
          MotionEntry(
            key: ValueKey((entry.$1, entry.$2, tile.key, i)),
            order: i,
            child: tile,
          ),
  ];
}

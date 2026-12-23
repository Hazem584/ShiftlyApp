import 'package:shiftly/core/utils/workspace_time.dart';
import 'package:shiftly/features/attendance/domain/entities/shift_models.dart';
import 'package:shiftly/features/fixed_shifts/domain/entities/eligible_shift_occurrence.dart';

(int firstDay, int lastDay) scheduleWeekBounds(DateTime month, int week) {
  final maxDay = DateTime(month.year, month.month + 1, 0).day;
  final firstDay = (week * 7 + 1).clamp(1, maxDay);
  return (firstDay, (firstDay + 6).clamp(1, maxDay));
}

(List<EligibleShiftOccurrence>, List<ShiftRecord>) selectEmployeeScheduleWeek({
  required DateTime month,
  required int firstDay,
  required int lastDay,
  required String timezone,
  required List<EligibleShiftOccurrence> entries,
  required List<ShiftRecord> shifts,
}) {
  bool visible(String date) {
    final day = DateTime.parse(date);
    return day.year == month.year &&
        day.month == month.month &&
        day.day >= firstDay &&
        day.day <= lastDay;
  }

  final orderedEntries =
      entries.where((entry) => visible(entry.operationalDate)).toList()
        ..sort((a, b) {
          final dateCmp = a.operationalDate.compareTo(b.operationalDate);
          if (dateCmp != 0) return dateCmp;
          return a.scheduledStartAt.compareTo(b.scheduledStartAt);
        });
  final orderedShifts = [...shifts]
    ..sort((a, b) => a.startsAt.compareTo(b.startsAt));
  return (
    orderedEntries,
    orderedShifts
        .where(
          (shift) => visible(WorkspaceTime.dateKey(shift.startsAt, timezone)),
        )
        .toList(),
  );
}

import 'package:shiftly/core/utils/workspace_time.dart';
import 'package:shiftly/features/attendance/domain/entities/shift_models.dart';
import 'package:shiftly/features/fixed_shifts/domain/entities/eligible_shift_occurrence.dart';

Set<int> scheduleDays(
  DateTime month,
  String timezone,
  List<EligibleShiftOccurrence> entries,
  List<ShiftRecord> shifts,
) {
  final dates = [
    for (final e in entries) DateTime.parse(e.operationalDate),
    for (final s in shifts) WorkspaceTime.inWorkspace(s.startsAt, timezone),
  ];
  return {
    for (final date in dates)
      if (date.year == month.year && date.month == month.month) date.day,
  };
}

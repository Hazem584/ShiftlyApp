import 'dart:math' as math;

import 'package:shiftly/features/attendance/domain/repositories/attendance_calendar_repository.dart';

typedef AttendanceOvertimePreview = ({
  int afterShift,
  int unusedBreak,
  int elapsed,
});

AttendanceOvertimePreview previewAttendanceOvertime(
  AttendanceCalendarEntry entry,
  DateTime start,
  DateTime end,
) {
  final attendance = entry.attendance;
  final scheduledStart = attendance?.scheduledStartAt ?? entry.shift?.startsAt;
  final scheduledEnd = attendance?.scheduledEndAt ?? entry.shift?.endsAt;
  final elapsed = math.max(0, end.difference(start).inMinutes);
  final late = scheduledStart == null
      ? 0
      : math.max(0, start.difference(scheduledStart).inMilliseconds);
  if (scheduledEnd == null) {
    return (afterShift: 0, unusedBreak: 0, elapsed: elapsed);
  }
  final afterShift = math.max(
    0,
    ((end.difference(scheduledEnd).inMilliseconds - late) / 60000).floor(),
  );
  final state = attendance?.breakState;
  if (late > 0 || end.isBefore(scheduledEnd) || scheduledStart == null) {
    return (afterShift: afterShift, unusedBreak: 0, elapsed: elapsed);
  }
  if (state == null) {
    final planned = attendance == null ? entry.shift?.breakMinutes ?? 0 : 0;
    return (afterShift: afterShift, unusedBreak: planned, elapsed: elapsed);
  }
  final allowance = state.startedAt == null
      ? (state.plannedMinutes ?? state.allowedMinutes)
      : state.allowedMinutes;
  var used = state.consumedSeconds ?? 0;
  final breakStart = state.startedAt;
  if (breakStart != null &&
      (state.endedAt == null || state.consumedSeconds == null)) {
    final stop = [
      scheduledEnd,
      end,
      ?state.endedAt,
    ].reduce((a, b) => a.isBefore(b) ? a : b);
    final beginning = breakStart.isAfter(start) ? breakStart : start;
    used += math.max(0, stop.difference(beginning).inSeconds);
  }
  final unused = math.max(0, ((allowance * 60 - used) / 60).floor());
  return (afterShift: afterShift, unusedBreak: unused, elapsed: elapsed);
}

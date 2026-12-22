import 'package:shiftly/core/utils/workspace_time.dart';
import 'package:shiftly/features/attendance/domain/entities/attendance_calendar_entry.dart';
import 'package:shiftly/features/attendance/domain/entities/attendance_calendar_month.dart';
import 'package:shiftly/features/attendance/domain/entities/shift_models.dart';
import 'package:shiftly/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:shiftly/features/attendance/domain/repositories/leave_request_repository.dart';
import 'package:shiftly/features/attendance/domain/services/attendance_calendar_month_inputs.dart';
import 'package:shiftly/features/attendance/domain/services/calendar_day_index.dart';
import 'package:timezone/timezone.dart' as timezone;

AttendanceCalendarMonth deriveAttendanceCalendarMonth({
  required String workspaceId,
  required String timezoneName,
  required int year,
  required int month,
  required List<ShiftRecord> shifts,
  required List<AttendanceRecordApi> attendance,
  required List<LeaveRequestRecord> leaveRequests,
  required DateTime nowUtc,
}) {
  final zone = WorkspaceTime.location(timezoneName);
  final monthStart = timezone.TZDateTime(zone, year, month);
  final monthEnd = timezone.TZDateTime(zone, year, month + 1);
  final validShifts = collectValidCalendarShifts(shifts, workspaceId);
  final att = collectValidCalendarAttendance(attendance, workspaceId);
  final approvedLeave = collectApprovedCalendarLeave(
    leaveRequests,
    workspaceId,
  );
  final index = CalendarDayIndex(
    validShifts,
    att.attendance.values,
    att.templateDays,
    timezoneName,
  );
  final days = <String, List<AttendanceCalendarEntry>>{};
  for (
    var day = monthStart;
    day.isBefore(monthEnd);
    day = timezone.TZDateTime(zone, day.year, day.month, day.day + 1)
  ) {
    final nextDay = timezone.TZDateTime(zone, day.year, day.month, day.day + 1);
    final key = WorkspaceTime.localDateKey(
      year: day.year,
      month: day.month,
      day: day.day,
    );
    final dayEntries = index.entries(
      key,
      day.toUtc(),
      nextDay.toUtc(),
      approvedLeave.values,
      nowUtc,
    );
    if (dayEntries.isNotEmpty) days[key] = dayEntries;
  }
  DateTime? nextRefresh;
  for (final shift in validShifts.values) {
    final end = shift.endsAt.toUtc();
    if (end.isAfter(nowUtc) &&
        (nextRefresh == null || end.isBefore(nextRefresh))) {
      nextRefresh = end;
    }
  }
  return AttendanceCalendarMonth(
    scheduledShifts: List.unmodifiable(validShifts.values),
    nextRefreshAt: nextRefresh,
    scheduledDates: Set.unmodifiable(index.scheduledDates),
    evaluatedAt: nowUtc,
    year: year,
    month: month,
    timezone: timezoneName,
    days: Map.unmodifiable(days),
  );
}

import 'package:shiftly/core/utils/workspace_time.dart';
import 'package:shiftly/features/attendance/domain/entities/attendance_calendar_entry.dart';
import 'package:shiftly/features/attendance/domain/entities/shift_models.dart';
import 'package:shiftly/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:shiftly/features/attendance/domain/repositories/leave_request_repository.dart';

import 'attendance_calendar_entry_builder.dart';

class CalendarDayIndex {
  CalendarDayIndex(
    Map<String, ShiftRecord> shifts,
    Iterable<AttendanceRecordApi> attendance,
    Map<String, String> templateDays,
    String zone,
  ) {
    final dates = <String, String>{};
    for (final shift in shifts.values) {
      final date = WorkspaceTime.dateKey(shift.startsAt, zone);
      dates[shift.id] = date;
      (_shifts[date] ??= {})
          .putIfAbsent(shift.employeeMembershipId, () => [])
          .add(shift);
    }
    for (final record in attendance) {
      final shift = shifts[record.shiftId];
      final date =
          templateDays[record.id] ??
          (shift != null &&
                  shift.employeeMembershipId == record.employeeMembershipId
              ? dates[shift.id]
              : null);
      if (date == null) continue;
      (_records[date] ??= {})
          .putIfAbsent(record.employeeMembershipId, () => [])
          .add(record);
    }
  }

  final _shifts = <String, Map<String, List<ShiftRecord>>>{};
  final _records = <String, Map<String, List<AttendanceRecordApi>>>{};
  Iterable<String> get scheduledDates => _shifts.keys;

  List<AttendanceCalendarEntry> entries(
    String date,
    DateTime start,
    DateTime end,
    Iterable<LeaveRequestRecord> leaves,
    DateTime now,
  ) {
    final leave = <String, LeaveRequestRecord>{};
    for (final item in leaves) {
      if (item.startsAt.isBefore(end) && item.endsAt.isAfter(start)) {
        leave.putIfAbsent(item.employeeMembershipId, () => item);
      }
    }
    final ids = <String>{
      ...?_shifts[date]?.keys,
      ...leave.keys,
      ...?_records[date]?.keys,
    };
    final result = [
      for (final id in ids)
        ?buildEmployeeCalendarEntry(
          employeeId: id,
          employeeShifts: _shifts[date]?[id] ?? const [],
          employeeLeave: leave[id],
          records: _records[date]?[id] ?? const [],
          nowUtc: now,
        ),
    ];
    result.sort(
      (a, b) => a.employee.displayName.compareTo(b.employee.displayName),
    );
    return List.unmodifiable(result);
  }
}

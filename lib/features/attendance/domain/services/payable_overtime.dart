import 'package:shiftly/features/attendance/domain/entities/attendance_record_api.dart';
import 'package:shiftly/features/attendance/domain/services/attendance_overtime.dart';

int payableOvertime(AttendanceRecordApi record) {
  final end = record.clockOutAt;
  if (end == null) return 0;
  final override = record.overtimeOverrideMinutes;
  if (override != null) return override;
  if (record.occurrenceKind == 'EXTRA') {
    return record.netWorkedMinutes ?? record.workedMinutes ?? 0;
  }
  if (record.netWorkedMinutes != null) return record.overtimeMinutes;
  return attendanceOvertimeMinutes(
    clockIn: record.clockInAt,
    clockOut: end,
    scheduledStart: record.scheduledStartAt ?? record.shift?.startsAt,
    scheduledEnd: record.scheduledEndAt ?? record.shift?.endsAt,
  );
}

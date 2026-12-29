import 'package:shiftly/features/attendance/domain/repositories/attendance_calendar_repository.dart';

typedef MonthStats = ({
  int worked,
  int extra,
  int attended,
  int late,
  int absent,
  List<({String date, AttendanceCalendarEntry entry})> days,
});
MonthStats teamMonth(AttendanceCalendarMonth month, String id) {
  int worked = 0, extra = 0, attended = 0, late = 0, absent = 0;
  final days = <({String date, AttendanceCalendarEntry entry})>[];
  for (final date in month.days.keys.toList()..sort()) {
    final entries = month.days[date]!.where(
      (e) => e.employeeMembershipId == id,
    );
    if (entries.isEmpty) continue;
    final e = entries.first;
    days.add((date: date, entry: e));
    if (e.status == CalendarAttendanceStatus.absent) absent++;
    if (e.status == CalendarAttendanceStatus.late) late++;
    if ([
      CalendarAttendanceStatus.late,
      CalendarAttendanceStatus.present,
    ].contains(e.status)) {
      attended++;
      for (final row in entries) {
        final a = row.attendance;
        worked += a?.netWorkedMinutes ?? a?.workedMinutes ?? 0;
        extra += a?.overtimeMinutes ?? 0;
      }
    }
  }
  return (
    worked: worked,
    extra: extra,
    attended: attended,
    late: late,
    absent: absent,
    days: days,
  );
}

String rateText(int count, int total) =>
    total == 0 ? '—' : '${(count * 100 / total).round()}%';
String durationText(int minutes) =>
    '${minutes ~/ 60}:${(minutes % 60).toString().padLeft(2, "0")}';

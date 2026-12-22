import 'package:shiftly/core/error/api_exception.dart';
import 'package:shiftly/core/utils/workspace_time.dart';
import 'package:shiftly/features/attendance/data/api_attendance_calendar_repository.dart';
import 'package:shiftly/features/attendance/domain/repositories/attendance_calendar_repository.dart';
import 'package:shiftly/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:shiftly/features/reports/domain/attendance_report.dart';

import 'report_data_fetchers.dart';

typedef ReportWindow = ({
  List<AttendanceRecordApi> records,
  List<AttendanceRecordApi>? shared,
});

Future<ReportWindow> loadAttendanceWindow(
  AttendanceRepository attendance,
  AttendanceCalendarRepository? calendar,
  String workspace,
  String timezone,
  ReportRange range,
  bool Function() current,
) async {
  final bounds = range.utcBounds(timezone);
  if (calendar is ApiAttendanceCalendarRepository &&
      !calendar.employeeOnly &&
      range.start.day == 1 &&
      range.end == DateTime.utc(range.start.year, range.start.month + 1, 0)) {
    final month = WorkspaceTime.monthUtcRange(
      year: range.start.year,
      month: range.start.month,
      timezoneName: timezone,
    );
    const margin = Duration(days: 2);
    // Only the calendar needs adjacent overnight shifts. Preserve the report limit.
    try {
      final shared = await fetchAllReportAttendance(attendance, workspace, (
        from: month.start.subtract(margin),
        to: month.end.add(margin),
      ), current);
      final records = shared
          .where(
            (r) =>
                !r.clockInAt.isBefore(bounds.from) &&
                !r.clockInAt.isAfter(bounds.to),
          )
          .toList();
      return (records: records, shared: shared);
    } on ApiException catch (error) {
      if (error.code != 'REPORT_SIZE_LIMIT') rethrow;
    }
  }
  return (
    records: await fetchAllReportAttendance(
      attendance,
      workspace,
      bounds,
      current,
    ),
    shared: null,
  );
}

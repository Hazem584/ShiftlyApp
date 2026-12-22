import 'attendance_report.dart';

abstract interface class AttendanceReportRepository {
  Future<AttendanceReport> load({
    required String workspaceId,
    required String workspaceName,
    required String timezone,
    required ReportRange range,
    required bool Function() isCurrent,
  });
}

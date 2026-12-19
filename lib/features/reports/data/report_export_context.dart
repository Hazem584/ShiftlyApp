import 'package:shiftly/features/reports/domain/attendance_report.dart';
import 'package:shiftly/features/reports/domain/report_export.dart';

class ReportReportContext {
  const ReportReportContext(this.report, this.employeeId, this.strings);
  final AttendanceReport report;
  final String? employeeId;
  final ReportLabels strings;
}

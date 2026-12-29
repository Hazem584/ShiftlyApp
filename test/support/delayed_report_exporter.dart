import 'dart:async';

import 'package:shiftly/features/reports/data/attendance_report_exporter.dart';
import 'package:shiftly/features/reports/domain/attendance_report.dart';
import 'package:shiftly/features/reports/domain/report_export.dart';

class DelayedReportExporter extends AttendanceReportExporter {
  bool started = false;
  final pending = Completer<ReportExportFile>();
  @override
  Future<ReportExportFile> create(
    AttendanceReport report, {
    required ReportFileFormat format,
    required ReportLabels strings,
    String? employeeId,
  }) {
    started = true;
    return pending.future;
  }
}

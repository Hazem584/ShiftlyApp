import 'package:flutter/material.dart';
import 'package:shiftly/features/reports/domain/report_export.dart';

import 'attendance_report_overview.dart';
import 'attendance_reports_cubit.dart';
import 'report_details_section.dart';

Widget reportOverviewBody(
  BuildContext context,
  AttendanceReportsState state,
  bool busy,
  bool exporting,
  bool showDetails,
  VoidCallback toggle,
  ValueChanged<ReportFileFormat> onExport,
) {
  final report = state.report!;
  return Column(
    key: const ValueKey('report-tab-overview'),
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ...buildReportOverviewSection(
        context,
        report: report,
        state: state,
        busy: busy,
        exporting: exporting,
        onExport: onExport,
      ),
      ...reportDetailsSection(
        context,
        report,
        state.employeeId,
        showDetails,
        toggle,
      ),
    ],
  );
}

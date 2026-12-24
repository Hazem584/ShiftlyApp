import 'package:flutter/material.dart';
import 'package:shiftly/features/reports/domain/report_export.dart';

import 'attendance_report_overview.dart';
import 'attendance_reports_cubit.dart';
import 'report_details_section.dart';
import 'report_loading_controls.dart';

Widget attendanceTab(
  BuildContext context,
  AttendanceReportsCubit cubit,
  AttendanceReportsState state,
  bool exporting,
  bool showDetails,
  VoidCallback toggle,
  ValueChanged<String> message,
  void Function(ReportFileFormat, AttendanceReportsState) export,
) {
  final busy = state.loading || exporting, report = state.report;
  return RefreshIndicator(
    onRefresh: () => exporting ? Future.value() : cubit.load(),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 920),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            ...reportLoadingControls(context, state, cubit, busy, message),
            if (report != null) ...[
              ...buildReportOverviewSection(
                context,
                report: report,
                state: state,
                busy: busy,
                exporting: exporting,
                onExport: (format) => export(format, state),
              ),
              ...reportDetailsSection(
                context,
                report,
                state.employeeId,
                showDetails,
                toggle,
              ),
            ],
          ],
        ),
      ),
    ),
  );
}

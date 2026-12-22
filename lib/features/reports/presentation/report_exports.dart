import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/widgets/busy_indicator.dart';
import 'package:shiftly/features/payroll/presentation/payslip_export_action.dart';
import 'package:shiftly/features/reports/domain/attendance_report.dart';
import 'package:shiftly/features/reports/domain/report_export.dart';
import 'package:shiftly/features/reports/presentation/attendance_reports_cubit.dart';

List<Widget> reportExports(
  BuildContext context, {
  required AttendanceReport report,
  required AttendanceReportsState state,
  required bool busy,
  required bool exporting,
  required void Function(ReportFileFormat) onExport,
}) {
  return [
    Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        FilledButton.icon(
          key: const Key('report-export-excel'),
          onPressed: busy ? null : () => onExport(ReportFileFormat.excel),
          icon: const Icon(Icons.table_chart_outlined),
          label: Text(context.tr('Export Excel')),
        ),
        OutlinedButton.icon(
          key: const Key('report-export-pdf'),
          onPressed: busy ? null : () => onExport(ReportFileFormat.pdf),
          icon: const Icon(Icons.picture_as_pdf_outlined),
          label: Text(context.tr('Export PDF')),
        ),
        if (state.employeeId != null &&
            report.rowsFor(state.employeeId).isNotEmpty)
          OutlinedButton.icon(
            key: const Key('report-export-payslip'),
            onPressed: busy
                ? null
                : () => exportPayslipPdf(
                    context,
                    report
                        .rowsFor(state.employeeId)
                        .first
                        .toPayslipInput(
                          workspaceName: report.workspaceName,
                          periodLabel: report.range.label,
                        ),
                  ),
            icon: const Icon(Icons.receipt_long_outlined),
            label: Text(context.tr('Payslip PDF')),
          ),
        if (exporting)
          const SizedBox.square(dimension: 24, child: BusyIndicator()),
      ],
    ),
  ];
}

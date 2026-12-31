import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/reports/domain/attendance_report.dart';
import 'package:shiftly/features/reports/domain/report_export.dart';
import 'package:shiftly/features/reports/presentation/attendance_report_totals.dart';
import 'package:shiftly/features/reports/presentation/attendance_reports_cubit.dart';
import 'package:shiftly/features/reports/presentation/widgets/report_analytics_card.dart';

import 'report_exports.dart';
import 'report_payroll_links.dart';
import 'widgets/month_comparison.dart';

List<Widget> buildReportOverviewSection(
  BuildContext context, {
  required AttendanceReport report,
  required AttendanceReportsState state,
  required bool busy,
  required bool exporting,
  required void Function(ReportFileFormat) onExport,
}) {
  final cubit = context.read<AttendanceReportsCubit>();
  return [
    const SizedBox(height: 16),
    DropdownButtonFormField<String>(
      key: ValueKey('${report.generatedAt}-${state.employeeId}'),
      initialValue: state.employeeId ?? '',
      isExpanded: true,
      decoration: InputDecoration(
        labelText: context.tr('Employee filter'),
        prefixIcon: const Icon(Icons.people_outline),
      ),
      items: [
        DropdownMenuItem(value: '', child: Text(context.tr('All employees'))),
        for (final emp in report.employees)
          DropdownMenuItem(
            value: emp.id,
            child: Text(
              emp.name,
              style: const TextStyle(fontFamilyFallback: ['Cairo']),
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
      onChanged: busy
          ? null
          : (id) => cubit.selectEmployee(id == '' ? null : id),
    ),
    const SizedBox(height: 12),
    ReportAnalyticsCard(report: report, employeeId: state.employeeId),
    if (state.period == ReportPeriod.monthly && !busy)
      MonthComparison(
        key: ObjectKey(report),
        report: report,
        employee: state.employeeId,
      ),
    const SizedBox(height: 12),
    ...reportExports(
      context,
      report: report,
      state: state,
      busy: busy,
      exporting: exporting,
      onExport: onExport,
    ),
    const SizedBox(height: 16),
    reportPayrollLinks(context, report, state, busy),
    const SizedBox(height: 12),
    Card(
      margin: EdgeInsets.zero,
      child: ExpansionTile(
        leading: const Icon(Icons.bar_chart_rounded),
        key: const PageStorageKey('attendance-report-totals'),
        title: Text(context.tr('Report totals')),
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: AttendanceReportTotals(
              metrics: report.totalsFor(state.employeeId),
            ),
          ),
        ],
      ),
    ),
  ];
}

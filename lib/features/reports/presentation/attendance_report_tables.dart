import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/reports/domain/attendance_report.dart';
import 'package:shiftly/features/reports/presentation/attendance_report_sources.dart';

import 'report_table.dart';

const _notes = [
  'Hours include approved closed records only. Open, pending and rejected records do not add hours.',
  'Overtime includes time after the shift, minus arrival delay. Unused break time is added at shift end for on-time attendance.',
  'Dates use clock-in time in the workspace timezone. Overnight work stays on the clock-in date. Recorded breaks are deducted.',
  'Attendance days count distinct approved clock-in dates per employee. No attendance does not prove absence.',
  'Monthly payroll deducts scheduled absences at the daily rate. Approved leave is paid.',
  'Partial periods show pay for attendance and paid leave in the selected dates.',
];

const _summaryColumns = [
  'Employee',
  'Attendance days',
  'Approved records',
  'Pending records',
  'Rejected records',
  'Open records',
  'Late records',
  'Late minutes',
  'Worked hours',
  'Extra shift hours',
  'Schedule excess hours',
  'Hourly rate',
  'Base pay',
  'Overtime pay',
  'Bonuses',
  'Salary advances',
  'Deductions',
  'Net payable',
];

const _detailColumns = [
  'Employee',
  'Clock in',
  'Clock out',
  'Review status',
  'Late minutes',
  'Worked hours',
];

List<Widget> buildReportTablesSection(
  BuildContext context, {
  required AttendanceReport report,
  required String? employeeId,
}) {
  final summarySource = AttendanceSummarySource(report.rowsFor(employeeId));
  final detailsSource = AttendanceDetailsSource(
    report,
    employeeId,
    AppLocalizations.of(context),
  );
  return [
    const SizedBox(height: 12),
    Card(
      child: ExpansionTile(
        title: Text(context.tr('Calculation notes')),
        children: [
          for (final note in _notes)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Text(context.tr(note)),
            ),
        ],
      ),
    ),
    const SizedBox(height: 16),
    if (detailsSource.rowCount == 0)
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Text(context.tr('No attendance in this period.')),
      ),
    if (summarySource.rowCount > 0)
      ReportTable(
        key: ValueKey('summary-${report.generatedAt}-$employeeId'),
        title: context.tr('Employee summary'),
        columns: _summaryColumns,
        source: summarySource,
      ),
    if (detailsSource.rowCount > 0) ...[
      const SizedBox(height: 16),
      ReportTable(
        key: ValueKey('details-${report.generatedAt}-$employeeId'),
        title: context.tr('Attendance details'),
        columns: _detailColumns,
        source: detailsSource,
      ),
    ],
  ];
}

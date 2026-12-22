import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/reports/domain/attendance_report.dart';

import 'attendance_report_tables.dart';

import 'report_stamp.dart';

List<Widget> reportDetailsSection(
  BuildContext context,
  AttendanceReport report,
  String? employeeId,
  bool expanded,
  VoidCallback toggle,
) => [
  const SizedBox(height: 12),
  Card(
    child: ListTile(
      leading: const Icon(Icons.fact_check_outlined),
      key: const Key('attendance-report-tables'),
      title: Text(context.tr('Attendance details')),
      trailing: Icon(expanded ? Icons.expand_less : Icons.expand_more),
      onTap: toggle,
    ),
  ),
  if (expanded)
    ...buildReportTablesSection(
      context,
      report: report,
      employeeId: employeeId,
    ),
  const SizedBox(height: 18),
  reportStamp(context, report),
];

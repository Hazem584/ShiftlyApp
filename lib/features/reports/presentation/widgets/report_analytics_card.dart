import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/reports/domain/attendance_report.dart';

import 'attendance_strip.dart';
import 'payroll_summary.dart';

class ReportAnalyticsCard extends StatelessWidget {
  const ReportAnalyticsCard({
    super.key,
    required this.report,
    required this.employeeId,
  });
  final AttendanceReport report;
  final String? employeeId;

  @override
  Widget build(BuildContext context) {
    final m = report.totalsFor(employeeId);
    final rows = report.rowsFor(employeeId);
    final absent = rows.fold<int>(0, (sum, row) => sum + row.absentDays);
    final total = m.attendanceDays + absent;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final rates = [
      (
        'On-time rate',
        (m.attendanceDays - m.lateDays).clamp(0, m.attendanceDays),
        const Color(0xff20b494),
      ),
      ('Late rate', m.lateDays, const Color(0xffefad44)),
      ('Absence rate', absent, colors.error),
    ];
    final attendance = Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Semantics(
              header: true,
              child: Text(
                context.tr('Attendance summary'),
                style: theme.textTheme.titleMedium,
              ),
            ),
            const SizedBox(height: 16),
            attendanceStrip(colors, total, rates),
            const SizedBox(height: 8),
            for (final (label, count, color) in rates)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: MergeSemantics(
                  child: Row(
                    children: [
                      Icon(Icons.circle, size: 10, color: color),
                      const SizedBox(width: 10),
                      Expanded(child: Text(context.tr(label))),
                      Text(
                        total == 0 ? '—' : '${(100 * count / total).round()}%',
                        style: theme.textTheme.titleSmall,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
    final pay = PayrollSummary(rows: rows);
    return LayoutBuilder(
      builder: (context, box) {
        if (box.maxWidth >= 730 &&
            MediaQuery.textScalerOf(context).scale(14) < 19) {
          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: pay),
                const SizedBox(width: 16),
                Expanded(child: attendance),
              ],
            ),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [pay, const SizedBox(height: 14), attendance],
        );
      },
    );
  }
}

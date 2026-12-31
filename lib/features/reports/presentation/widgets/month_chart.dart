import 'dart:math';

import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/widgets/motion_helpers.dart';

import '../../domain/attendance_report.dart';

class MonthChart extends StatelessWidget {
  const MonthChart(this.current, this.previous, this.employee, {super.key});
  final AttendanceReport current, previous;
  final String? employee;
  @override
  Widget build(BuildContext context) {
    final a = current.totalsFor(employee), b = previous.totalsFor(employee);
    final colors = Theme.of(context).colorScheme;
    return Column(
      children: [
        for (final (label, x, y) in [
          ('Attendance days', a.attendanceDays, b.attendanceDays),
          ('Late days', a.lateDays, b.lateDays),
          ('Minutes worked', a.workMinutes, b.workMinutes),
        ])
          ExpansionTile(
            initiallyExpanded: label == 'Attendance days',
            title: Text(context.tr(label)),
            trailing: Text(
              '${x > y ? "+" : ""}${x - y}',
              textDirection: TextDirection.ltr,
            ),
            children: [
              for (final (month, value, color) in [
                (current.range.startKey, x, colors.primary),
                (previous.range.startKey, y, colors.secondary),
              ])
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(child: Text(month.substring(0, 7))),
                          Text('$value'),
                        ],
                      ),
                      const SizedBox(height: 5),
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: value / max(1, max(x, y))),
                        duration: motionDuration(context, 380),
                        builder: (_, v, _) => LinearProgressIndicator(
                          value: v,
                          minHeight: 9,
                          color: color,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

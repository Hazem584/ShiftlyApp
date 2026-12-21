import 'package:flutter/material.dart';
import 'package:shiftly/core/theme/employee_design.dart';
import 'package:shiftly/features/dashboard/domain/entities/manager_dashboard_summary.dart';
import 'package:shiftly/features/manager_experience/presentation/manager_attendance_bars.dart';

import 'manager_attendance_counts.dart';

class ManagerAttendanceOverview extends StatelessWidget {
  const ManagerAttendanceOverview({required this.summary, super.key});
  final ManagerDashboardSummary summary;
  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: dark ? EmployeeDesign.heroDark : EmployeeDesign.hero,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          managerAttendanceCounts(context, summary),
          ...buildManagerAttendanceBars(context, summary),
        ],
      ),
    );
  }
}

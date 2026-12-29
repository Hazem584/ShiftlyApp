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
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: dark
              ? const [EmployeeDesign.heroDark, Color(0xFF171E38)]
              : const [EmployeeDesign.hero, Color(0xFF232C54)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withValues(alpha: dark ? 0.10 : 0.08),
        ),
        boxShadow: [
          BoxShadow(
            color: EmployeeDesign.hero.withValues(alpha: dark ? 0.28 : 0.18),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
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

import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/theme/employee_design.dart';
import 'package:shiftly/core/widgets/animated_number_text.dart';
import 'package:shiftly/features/dashboard/domain/entities/manager_dashboard_summary.dart';
import 'package:shiftly/features/employees/domain/entities/employee_attendance_filter.dart';
import 'package:shiftly/features/manager_experience/presentation/manager_attendance_kpi_links.dart';

Widget managerAttendanceCounts(
  BuildContext context,
  ManagerDashboardSummary summary,
) {
  final total = managerKpiLink(
    const Key('kpi-on-shift'),
    MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.tr('TODAY’S ATTENDANCE'),
            style: const TextStyle(
              color: EmployeeDesign.heroText,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          AnimatedNumberText(
            value: summary.clockedInNow.toDouble(),
            format: (v) => '${v.round()}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 40,
              fontWeight: FontWeight.w600,
              height: 1.1,
            ),
          ),
          Text(
            summary.scheduledToday == 0
                ? context.tr('of {count} on the team', {
                    'count': '${summary.totalEmployees}',
                  })
                : context.tr('of {count} on shift', {
                    'count': '${summary.scheduledToday}',
                  }),
            style: const TextStyle(color: EmployeeDesign.heroText),
          ),
        ],
      ),
    ),
    () => openManagerTeamFilter(context, EmployeeAttendanceFilter.onShift),
  );
  final details = managerAttendanceDetailCounts(context, summary);
  return LayoutBuilder(
    builder: (context, box) {
      final stack =
          box.maxWidth < 260 || MediaQuery.textScalerOf(context).scale(16) > 22;
      if (stack) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [total, const SizedBox(height: 12), details],
        );
      }
      return Row(
        children: [
          Expanded(child: total),
          const SizedBox(
            height: 80,
            child: VerticalDivider(color: Color(0xFF414966), width: 32),
          ),
          Expanded(child: details),
        ],
      );
    },
  );
}

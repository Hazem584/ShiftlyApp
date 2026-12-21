import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/theme/employee_design.dart';
import 'package:shiftly/features/dashboard/domain/entities/manager_dashboard_summary.dart';

Widget managerAttendanceCounts(
  BuildContext context,
  ManagerDashboardSummary summary,
) {
  const subStyle = TextStyle(color: EmployeeDesign.heroText);
  final total = MergeSemantics(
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
        const SizedBox(height: 16),
        Text(
          '${summary.clockedInNow}',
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
          style: subStyle,
        ),
      ],
    ),
  );
  final details = Column(
    mainAxisAlignment: MainAxisAlignment.center,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        context.tr('{count} late', {'count': '${summary.lateToday}'}),
        style: const TextStyle(
          color: Color(0xFFFFCC83),
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
      const SizedBox(height: 8),
      Text(
        context.tr('{count} absent', {'count': '${summary.missedToday}'}),
        style: const TextStyle(
          color: Color(0xFFFF9E9E),
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
      const SizedBox(height: 8),
      Text(
        context.tr('{count} on leave', {'count': '${summary.onApprovedLeave}'}),
        style: subStyle,
      ),
    ],
  );
  return LayoutBuilder(
    builder: (context, box) {
      final stack =
          box.maxWidth < 260 || MediaQuery.textScalerOf(context).scale(16) > 22;
      if (stack) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [total, const SizedBox(height: 16), details],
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

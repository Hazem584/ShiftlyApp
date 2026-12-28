import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/theme/employee_design.dart';
import 'package:shiftly/core/utils/app_haptics.dart';
import 'package:shiftly/core/widgets/animated_number_text.dart';
import 'package:shiftly/core/widgets/animated_press_scale.dart';
import 'package:shiftly/features/dashboard/domain/entities/manager_dashboard_summary.dart';
import 'package:shiftly/features/employees/domain/entities/employee_attendance_filter.dart';
import 'package:shiftly/features/employees/presentation/cubit/employees_cubit.dart';

void openManagerTeamFilter(
  BuildContext context,
  EmployeeAttendanceFilter filter,
) {
  hapticSelection();
  try {
    context.read<EmployeesCubit>().load(
      attendanceFilter: filter,
      refresh: true,
    );
  } catch (_) {}
  context.go('/employees');
}

Widget managerKpiLink(Key key, Widget child, VoidCallback onTap) =>
    AnimatedPressScale(
      child: InkWell(
        key: key,
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
          child: child,
        ),
      ),
    );

Widget managerAttendanceDetailCounts(
  BuildContext context,
  ManagerDashboardSummary summary,
) => Column(
  mainAxisAlignment: MainAxisAlignment.center,
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    managerKpiLink(
      const Key('kpi-late'),
      AnimatedNumberText(
        value: summary.lateToday.toDouble(),
        format: (v) => context.tr('{count} late', {'count': '${v.round()}'}),
        style: const TextStyle(
          color: Color(0xFFFFCC83),
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
      () => openManagerTeamFilter(context, EmployeeAttendanceFilter.late),
    ),
    managerKpiLink(
      const Key('kpi-absent'),
      AnimatedNumberText(
        value: summary.missedToday.toDouble(),
        format: (v) => context.tr('{count} absent', {'count': '${v.round()}'}),
        style: const TextStyle(
          color: Color(0xFFFF9E9E),
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
      () => openManagerTeamFilter(context, EmployeeAttendanceFilter.absent),
    ),
    managerKpiLink(
      const Key('kpi-on-leave'),
      AnimatedNumberText(
        value: summary.onApprovedLeave.toDouble(),
        format: (v) =>
            context.tr('{count} on leave', {'count': '${v.round()}'}),
        style: const TextStyle(color: EmployeeDesign.heroText),
      ),
      () {
        hapticSelection();
        context.go('/work?tab=requests');
      },
    ),
  ],
);

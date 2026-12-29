import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/widgets/dashboard_refresh.dart';
import 'package:shiftly/core/widgets/motion_entry.dart';
import 'package:shiftly/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:shiftly/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:shiftly/features/dashboard/presentation/widgets/dashboard_actions.dart';
import 'package:shiftly/features/dashboard/presentation/widgets/employee_dashboard_attendance_section.dart';
import 'package:shiftly/features/dashboard/presentation/widgets/employee_dashboard_footer_cards.dart';
import 'package:shiftly/features/dashboard/presentation/widgets/employee_dashboard_header.dart';
import 'package:shiftly/features/employee_experience/presentation/employee_quick_actions.dart';
import 'package:shiftly/features/fixed_shifts/presentation/cubit/fixed_shifts_cubit.dart';

class EmployeeDashboardView extends StatelessWidget {
  const EmployeeDashboardView({
    super.key,
    required this.data,
    required this.state,
    this.now,
  });

  final DateTime Function()? now;
  final EmployeeDashboardData data;
  final DashboardLoaded state;

  @override
  Widget build(BuildContext context) => DashboardRefresh(
    onRefresh: () => Future.wait([
      context.read<DashboardCubit>().load(refresh: true),
      context.read<FlexibleAttendanceCubit>().load(refresh: true),
    ]),
    child: ListView(
      key: const Key('employee-dashboard-content'),
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
      children: [
        MotionEntry(
          order: 0,
          child: EmployeeDashboardHeader(data: data, state: state),
        ),
        const SizedBox(height: 20),
        EmployeeDashboardAttendanceSection(timezone: data.timezone, now: now),
        const SizedBox(height: 14),
        MotionEntry(
          order: 1,
          child: EmployeeQuickActions(summary: data.summary, dashboard: data),
        ),
        const SizedBox(height: 12),
        MotionEntry(order: 2, child: const DashboardActions.employee()),
        const SizedBox(height: 16),
        EmployeeDashboardFooterCards(data: data),
      ],
    ),
  );
}

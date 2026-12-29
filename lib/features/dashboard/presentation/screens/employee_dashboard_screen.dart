import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/widgets/animated_fade_switch.dart';
import 'package:shiftly/core/widgets/empty_state.dart';
import 'package:shiftly/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:shiftly/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:shiftly/features/dashboard/presentation/widgets/dashboard_loading.dart';
import 'package:shiftly/features/dashboard/presentation/widgets/employee_dashboard_attendance_section.dart';
import 'package:shiftly/features/dashboard/presentation/widgets/employee_dashboard_view.dart';
import 'package:shiftly/features/fixed_shifts/presentation/cubit/flexible_attendance_cubit.dart';

class EmployeeDashboardScreen extends StatelessWidget {
  const EmployeeDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<DashboardCubit, DashboardState>(
        builder: (context, state) => AnimatedFadeSwitch(
          child: switch (state) {
            DashboardLoading() => KeyedSubtree(
              key: const ValueKey('employee-dashboard-loading'),
              child: _pending(context),
            ),
            DashboardLoaded(:final data) when data is EmployeeDashboardData =>
              EmployeeDashboardView(
                key: const ValueKey('employee-dashboard-loaded'),
                data: data,
                state: state,
              ),
            DashboardLoaded() => const SizedBox.shrink(
              key: ValueKey('employee-dashboard-empty'),
            ),
            DashboardError(:final failure) => EmptyState(
              key: const ValueKey('employee-dashboard-error'),
              icon: Icons.cloud_off_outlined,
              title: context.tr('Could not load your overview'),
              message: failure.message,
              action: FilledButton.icon(
                onPressed: context.read<DashboardCubit>().load,
                icon: const Icon(Icons.refresh_rounded),
                label: Text(context.tr('Try again')),
              ),
            ),
          },
        ),
      );
  Widget _pending(BuildContext context) {
    final scope = context.read<DashboardCubit>().scope;
    final shifts = context.watch<FlexibleAttendanceCubit?>();
    return DashboardLoadingView(
      employee: true,
      attendance: scope != null && scope == shifts?.scope
          ? EmployeeDashboardAttendanceSection(timezone: scope.timezone)
          : null,
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/widgets/animated_fade_switch.dart';
import 'package:shiftly/core/widgets/empty_state.dart';
import 'package:shiftly/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:shiftly/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:shiftly/features/dashboard/presentation/widgets/dashboard_loading.dart';
import 'package:shiftly/features/dashboard/presentation/widgets/manager_dashboard_content.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: BlocBuilder<DashboardCubit, DashboardState>(
        builder: (context, state) => AnimatedFadeSwitch(
          child: switch (state) {
            DashboardLoading() => const DashboardLoadingView(
              key: ValueKey('manager-dashboard-loading'),
            ),
            DashboardLoaded(:final data) when data is ManagerDashboardData =>
              ManagerDashboardContent(
                key: const ValueKey('manager-dashboard-loaded'),
                data: data,
                state: state,
              ),
            DashboardLoaded() => const SizedBox.shrink(
              key: ValueKey('manager-dashboard-empty'),
            ),
            DashboardError(:final failure) => EmptyState(
              key: const ValueKey('manager-dashboard-error'),
              icon: Icons.cloud_off_outlined,
              title: context.tr('Dashboard unavailable'),
              message: failure.message,
              action: FilledButton.icon(
                onPressed: context.read<DashboardCubit>().load,
                icon: const Icon(Icons.refresh_rounded),
                label: Text(context.tr('Try again')),
              ),
            ),
          },
        ),
      ),
    ),
  );
}

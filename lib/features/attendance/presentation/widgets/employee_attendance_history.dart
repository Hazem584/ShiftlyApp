import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/theme/app_theme.dart';
import 'package:shiftly/core/widgets/animated_fade_switch.dart';
import 'package:shiftly/core/widgets/app_content_loading.dart';
import 'package:shiftly/core/widgets/busy_indicator.dart';
import 'package:shiftly/core/widgets/empty_state.dart';
import 'package:shiftly/core/widgets/refresh_progress_bar.dart';
import 'package:shiftly/features/attendance/presentation/cubit/employee_attendance_cubit.dart';
import 'package:shiftly/features/attendance/presentation/widgets/attendance_records_list.dart';
import 'package:shiftly/features/fixed_shifts/presentation/cubit/fixed_shifts_cubit.dart';
import 'package:shiftly/features/fixed_shifts/presentation/widgets/flexible_attendance_panel.dart';

import 'history_correction_action.dart';

class EmployeeAttendanceHistory extends StatelessWidget {
  const EmployeeAttendanceHistory({
    super.key,
    required this.timezone,
    this.includeControls = true,
  });
  final String timezone;
  final bool includeControls;

  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<EmployeeAttendanceCubit, EmployeeAttendanceState>(
    builder: (context, state) => RefreshIndicator(
      onRefresh: () => Future.wait([
        context.read<EmployeeAttendanceCubit>().load(refresh: true),
        if (includeControls)
          context.read<FlexibleAttendanceCubit>().load(refresh: true),
      ]),
      child: ListView(
        key: const Key('employee-attendance-list'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 28),
        children: [
          if (includeControls) FlexibleAttendancePanel(timezone: timezone),
          if (includeControls) const SizedBox(height: AppSpacing.l),
          RefreshProgressBar(
            visible: state.refreshing && state.records.isNotEmpty,
          ),
          AnimatedFadeSwitch(
            child: state.initialLoading
                ? const AppContentLoading(
                    key: ValueKey('history-loading'),
                    label: 'Loading attendance',
                  )
                : state.records.isEmpty
                ? EmptyState(
                    key: const ValueKey('history-empty'),
                    icon: state.failure == null
                        ? Icons.history_toggle_off_rounded
                        : Icons.cloud_off_outlined,
                    title: state.failure == null
                        ? 'No attendance history'
                        : 'Could not load attendance',
                    message:
                        state.failure?.message ??
                        'Your clock-in and clock-out records will appear here.',
                  )
                : AttendanceRecordsList(
                    key: const ValueKey('history-content'),
                    records: state.records,
                    timezone: timezone,
                    title: context.tr('Attendance history'),
                    trailing: (record) =>
                        historyCorrectionAction(context, record, timezone),
                  ),
          ),
          if (state.hasMore)
            OutlinedButton(
              onPressed: state.loadingMore
                  ? null
                  : context.read<EmployeeAttendanceCubit>().loadMore,
              child: state.loadingMore
                  ? const SizedBox.square(dimension: 20, child: BusyIndicator())
                  : Text(context.tr('Load more')),
            ),
        ],
      ),
    ),
  );
}

import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/theme/app_theme.dart';
import 'package:shiftly/core/widgets/app_content_loading.dart';
import 'package:shiftly/core/widgets/empty_state.dart';
import 'package:shiftly/core/widgets/refresh_progress_bar.dart';
import 'package:shiftly/features/attendance/presentation/cubit/employee_attendance_state.dart';
import 'package:shiftly/features/attendance/presentation/widgets/attendance_records_data_table.dart';
import 'package:shiftly/features/fixed_shifts/presentation/widgets/flexible_attendance_panel.dart';

import 'history_correction_action.dart';

Widget buildEmployeeAttendanceHistoryHeader({
  required BuildContext context,
  required EmployeeAttendanceState state,
  required String timezone,
  required bool includeControls,
  required bool wide,
}) => Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: [
    if (includeControls) ...[
      FlexibleAttendancePanel(timezone: timezone),
      const SizedBox(height: AppSpacing.l),
    ],
    RefreshProgressBar(visible: state.refreshing && state.records.isNotEmpty),
    if (state.initialLoading)
      const AppContentLoading(
        key: ValueKey('history-loading'),
        label: 'Loading attendance',
      )
    else if (state.records.isEmpty)
      EmptyState(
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
    else ...[
      Semantics(
        header: true,
        child: Text(
          context.tr('Attendance history'),
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
      const SizedBox(height: AppSpacing.s),
      if (wide)
        AttendanceRecordsDataTable(
          records: state.records,
          timezone: timezone,
          trailing: (r) => historyCorrectionAction(context, r, timezone),
        ),
    ],
  ],
);

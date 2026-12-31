import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/widgets/app_content_loading.dart';
import 'package:shiftly/core/widgets/refresh_progress_bar.dart';
import 'package:shiftly/core/widgets/scenes/activity.dart';
import 'package:shiftly/core/widgets/scenes/scene_view.dart';
import 'package:shiftly/features/attendance/presentation/cubit/attendance_calendar_cubit.dart';
import 'package:shiftly/features/fixed_shifts/presentation/cubit/fixed_shifts_cubit.dart';

import 'employee_attendance_gate.dart';

List<Widget> employeeScheduleStatus(
  BuildContext context,
  AttendanceCalendarState calendar, {
  required VoidCallback onRetry,
  FlexibleAttendanceState? state,
  String timezone = "UTC",
  bool hasContent = false,
}) => [
  if (state != null &&
      !state.loading &&
      !state.refreshing &&
      (state.recovery != null ||
          state.recoveryBlocked ||
          state.legacyReviewRequired)) ...[
    EmployeeAttendanceGate(state: state, timezone: timezone),
    const SizedBox(height: 16),
  ],
  if (!hasContent && calendar.loading && calendar.data == null)
    const AppContentLoading(label: 'Loading calendar', compact: true),
  if (hasContent || calendar.data != null)
    RefreshProgressBar(visible: calendar.loading || calendar.refreshing),
  if (calendar.failure != null) ...[
    Text(
      calendar.failure!.message,
      style: TextStyle(color: Theme.of(context).colorScheme.error),
    ),
    TextButton(onPressed: onRetry, child: Text(context.tr('Retry'))),
  ],
];
Widget emptySchedule(BuildContext context) => Column(
  children: [
    const SizedBox(height: 30),
    const SizedBox(width: 174, child: SceneView(Activity.coffee, 12)),
    Text(
      context.tr('No scheduled shifts in this week.'),
      textAlign: TextAlign.center,
    ),
  ],
);

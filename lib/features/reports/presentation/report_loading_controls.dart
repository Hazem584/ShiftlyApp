import 'package:flutter/material.dart';
import 'package:shiftly/core/widgets/app_content_loading.dart';
import 'package:shiftly/core/widgets/refresh_progress_bar.dart';
import 'package:shiftly/features/reports/presentation/attendance_report_actions.dart';
import 'package:shiftly/features/reports/presentation/attendance_report_controls.dart';
import 'package:shiftly/features/reports/presentation/attendance_reports_cubit.dart';

List<Widget> reportLoadingControls(
  BuildContext context,
  AttendanceReportsState state,
  AttendanceReportsCubit cubit,
  bool busy,
  ValueChanged<String> message,
) => [
  ...buildReportPeriodControls(
    context,
    state: state,
    busy: busy,
    onChooseRange: () => chooseAttendanceReportRange(context, state, message),
  ),
  if (state.loading && state.report == null)
    const AppContentLoading(label: 'Loading report')
  else
    RefreshProgressBar(visible: state.loading),
  if (state.failure != null)
    ...buildReportFailureBanner(
      context,
      state.failure!.message,
      busy: busy,
      onRefresh: cubit.load,
    ),
];

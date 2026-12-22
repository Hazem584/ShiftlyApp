import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/widgets/app_tab_selector.dart';
import 'package:shiftly/features/reports/domain/attendance_report.dart';
import 'package:shiftly/features/reports/presentation/attendance_reports_cubit.dart';

List<Widget> buildReportFailureBanner(
  BuildContext context,
  String message, {
  required bool busy,
  required VoidCallback onRefresh,
}) => [
  const SizedBox(height: 16),
  Text(context.tr(message)),
  Align(
    alignment: AlignmentDirectional.centerStart,
    child: FilledButton.icon(
      onPressed: busy ? null : onRefresh,
      icon: const Icon(Icons.refresh),
      label: Text(context.tr('Refresh report')),
    ),
  ),
];

List<Widget> buildReportPeriodControls(
  BuildContext context, {
  required AttendanceReportsState state,
  required bool busy,
  required VoidCallback onChooseRange,
}) {
  final cubit = context.read<AttendanceReportsCubit>();
  return [
    AbsorbPointer(
      absorbing: busy,
      child: AppTabSelector(
        highlight: true,
        labels: const ['Weekly', 'Monthly', 'Choose period'],
        selectedIndex: state.period.index,
        onSelected: (i) {
          if (busy) return;
          final selected = ReportPeriod.values[i];
          if (selected == ReportPeriod.custom) {
            onChooseRange();
          } else {
            cubit.selectPeriod(selected);
          }
        },
      ),
    ),
    const SizedBox(height: 6),
    Row(
      children: [
        IconButton(
          tooltip: context.tr('Previous period'),
          onPressed: busy ? null : () => cubit.move(-1),
          icon: const Icon(Icons.chevron_left),
        ),
        Expanded(
          child: TextButton(
            onPressed: busy ? null : onChooseRange,
            child: Text(
              state.period == ReportPeriod.monthly && state.range != null
                  ? DateFormat.yMMMM(
                      Localizations.localeOf(context).languageCode,
                    ).format(state.range!.start)
                  : state.range?.label ?? context.tr('Report period'),
              textAlign: TextAlign.center,
            ),
          ),
        ),
        IconButton(
          tooltip: context.tr('Next period'),
          onPressed: busy ? null : () => cubit.move(1),
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    ),
    if (state.period == ReportPeriod.weekly)
      Text(
        context.tr('Weeks run Saturday through Friday.'),
        style: Theme.of(context).textTheme.bodySmall,
      ),
  ];
}

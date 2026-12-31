import 'package:flutter/material.dart';
import 'package:shiftly/core/models/pay_type.dart';
import 'package:shiftly/core/widgets/animated_fade_switch.dart';
import 'package:shiftly/core/widgets/app_tab_selector.dart';
import 'package:shiftly/features/reports/domain/report_export.dart';

import 'attendance_reports_cubit.dart';
import 'report_overview_body.dart';
import 'widgets/report_payroll_tab.dart';

List<Widget> reportTabs(
  BuildContext context,
  AttendanceReportsState state,
  bool busy,
  bool exporting,
  int tab,
  bool details,
  PayType? filter,
  ValueChanged<int> select,
  VoidCallback toggle,
  ValueChanged<ReportFileFormat> exportFile,
  ValueChanged<PayType?> change,
) => [
  const SizedBox(height: 14),
  AppTabSelector(
    labels: const ['Overview', 'Payroll'],
    selectedIndex: tab,
    onSelected: select,
  ),
  AnimatedFadeSwitch(
    child: tab == 0
        ? reportOverviewBody(
            context,
            state,
            busy,
            exporting,
            details,
            toggle,
            exportFile,
          )
        : ReportPayrollTab(
            rows: state.report!.rowsFor(state.employeeId),
            selectedType: filter,
            onTypeChanged: change,
          ),
  ),
];

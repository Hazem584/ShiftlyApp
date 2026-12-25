import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/models/pay_type.dart';
import 'package:shiftly/core/widgets/animated_fade_switch.dart';
import 'package:shiftly/core/widgets/app_tab_selector.dart';
import 'package:shiftly/core/widgets/refresh_progress_bar.dart';
import 'package:shiftly/features/reports/domain/report_export.dart';
import 'package:shiftly/features/reports/presentation/attendance_report_actions.dart';
import 'package:shiftly/features/reports/presentation/attendance_report_overview.dart';
import 'package:shiftly/features/reports/presentation/attendance_reports_cubit.dart';
import 'package:shiftly/features/reports/presentation/widgets/report_payroll_tab.dart';

import 'attendance_reports_screen.dart';
import 'report_app_bar.dart';
import 'report_details_section.dart';
import 'report_loading_controls.dart';

class AttendanceReportsScreenState extends State<AttendanceReportsScreen> {
  bool _exporting = false, _showDetails = false;
  int _tab = 0;
  PayType? _payTypeFilter;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(context.read<AttendanceReportsCubit>().open());
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: reportAppBar(context, _exporting),
    body: BlocConsumer<AttendanceReportsCubit, AttendanceReportsState>(
      listenWhen: (b, a) => b.range != null && a.range == null,
      listener: (context, _) =>
          unawaited(context.read<AttendanceReportsCubit>().open()),
      builder: (context, state) {
        final cubit = context.read<AttendanceReportsCubit>();
        final busy = state.loading || _exporting, report = state.report;
        return RefreshIndicator(
          onRefresh: () => _exporting ? Future.value() : cubit.load(),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 920),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  RefreshProgressBar(visible: state.loading && report != null),
                  ...reportLoadingControls(
                    context,
                    state,
                    cubit,
                    busy,
                    _message,
                  ),
                  if (report != null) ...[
                    const SizedBox(height: 14),
                    AppTabSelector(
                      labels: const ['Overview', 'Payroll'],
                      selectedIndex: _tab,
                      onSelected: (i) => setState(() => _tab = i),
                    ),
                    AnimatedFadeSwitch(
                      child: _tab == 0
                          ? Column(
                              key: const ValueKey('report-tab-overview'),
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                ...buildReportOverviewSection(
                                  context,
                                  report: report,
                                  state: state,
                                  busy: busy,
                                  exporting: _exporting,
                                  onExport: (f) => _export(f, state),
                                ),
                                ...reportDetailsSection(
                                  context,
                                  report,
                                  state.employeeId,
                                  _showDetails,
                                  () => setState(
                                    () => _showDetails = !_showDetails,
                                  ),
                                ),
                              ],
                            )
                          : ReportPayrollTab(
                              rows: report.rowsFor(state.employeeId),
                              selectedType: _payTypeFilter,
                              onTypeChanged: (t) =>
                                  setState(() => _payTypeFilter = t),
                            ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    ),
  );

  Future<void> _export(ReportFileFormat f, AttendanceReportsState state) async {
    if (_exporting) return;
    await runAttendanceReportExport(
      context: context,
      format: f,
      state: state,
      customExporter: widget.exporter,
      customDelivery: widget.fileDelivery,
      setExporting: (v) => setState(() => _exporting = v),
      onMessage: _message,
    );
  }

  void _message(String m) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.tr(m))));
}

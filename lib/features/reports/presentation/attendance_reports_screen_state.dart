import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/models/pay_type.dart';
import 'package:shiftly/core/widgets/dashboard_refresh.dart';
import 'package:shiftly/core/widgets/refresh_progress_bar.dart';
import 'package:shiftly/features/reports/domain/report_export.dart';
import 'package:shiftly/features/reports/presentation/attendance_report_actions.dart';
import 'package:shiftly/features/reports/presentation/attendance_reports_cubit.dart';

import 'attendance_reports_screen.dart';
import 'report_app_bar.dart';
import 'report_loading_controls.dart';
import 'report_tabs.dart';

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
        return DashboardRefresh(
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
                  if (report != null)
                    ...reportTabs(
                      context,
                      state,
                      busy,
                      _exporting,
                      _tab,
                      _showDetails,
                      _payTypeFilter,
                      (i) => setState(() => _tab = i),
                      () => setState(() => _showDetails = !_showDetails),
                      (f) => _export(f, state),
                      (t) => setState(() => _payTypeFilter = t),
                    ),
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

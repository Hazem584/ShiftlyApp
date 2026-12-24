import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/payroll/domain/book_repository.dart';
import 'package:shiftly/features/payroll/presentation/book_home.dart';
import 'package:shiftly/features/reports/domain/report_export.dart';
import 'package:shiftly/features/reports/presentation/attendance_report_actions.dart';
import 'package:shiftly/features/reports/presentation/attendance_reports_cubit.dart';

import 'attendance_reports_screen.dart';
import 'attendance_tab.dart';
import 'report_app_bar.dart';

class AttendanceReportsScreenState extends State<AttendanceReportsScreen> {
  bool _exporting = false;
  bool _showDetails = false;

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
        final report = state.report;
        final attendance = attendanceTab(
          context,
          cubit,
          state,
          _exporting,
          _showDetails,
          () => setState(() => _showDetails = !_showDetails),
          _message,
          _export,
        );
        if (report == null || !getIt.isRegistered<BookRepository>()) {
          return attendance;
        }
        return bookHome(
          context,
          report.workspaceId,
          report.workspaceName,
          dayKey(DateTime.now()),
          attendance: attendance,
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

  void _message(String message) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.tr(message))));
}

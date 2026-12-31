import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/widgets/dashboard_card_loading.dart';

import '../../domain/attendance_report.dart';
import '../attendance_reports_cubit.dart';
import 'month_chart.dart';
import 'month_comparison.dart';

class MonthComparisonState extends State<MonthComparison> {
  AttendanceReport? previous;
  bool loading = false, failed = false;

  Future<void> load() async {
    if (loading) return;
    setState(() {
      loading = true;
      failed = false;
    });
    try {
      final result = await context.read<AttendanceReportsCubit>().previousMonth(
        widget.report,
      );
      if (mounted) {
        setState(() {
          previous = result;
          loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          failed = true;
          loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = previous;
    return ExpansionTile(
      leading: const Icon(Icons.bar_chart_rounded),
      title: Text(context.tr('Compare with previous month')),
      onExpansionChanged: (open) {
        if (open && data == null) load();
      },
      children: [
        if (failed)
          TextButton.icon(
            onPressed: load,
            icon: const Icon(Icons.refresh),
            label: Text(context.tr('Unable to compare. Try again')),
          )
        else if (data == null)
          const DashboardCardLoading(kind: DashboardCardKind.review)
        else if (data.employees.isEmpty ||
            widget.employee != null &&
                !data.employees.any((e) => e.id == widget.employee))
          Text(context.tr('No matching data last month'))
        else
          MonthChart(widget.report, data, widget.employee),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/attendance/domain/entities/attendance_record_api.dart';
import 'package:shiftly/features/dashboard/domain/entities/employee_dashboard_summary.dart';
import 'package:shiftly/features/employee_experience/presentation/employee_payroll_row.dart';

String breakdownTitle(PayrollBreakdownKind kind) => switch (kind) {
  PayrollBreakdownKind.overtime => 'Overtime breakdown',
  PayrollBreakdownKind.lateness => 'Lateness breakdown',
  _ => 'Absence breakdown',
};

String breakdownEmpty(PayrollBreakdownKind kind) => switch (kind) {
  PayrollBreakdownKind.overtime => 'No overtime recorded this month.',
  PayrollBreakdownKind.lateness => 'No late arrivals recorded this month.',
  _ => 'No absences recorded this month.',
};

String breakdownFormula(
  BuildContext context, {
  required PayrollBreakdownKind kind,
  required EmployeeDashboardSummary s,
  required double dailyRate,
  required bool hidden,
}) {
  String money(double v) =>
      hidden ? '••••••' : '${v.toStringAsFixed(2)} ${s.currency}';
  return switch (kind) {
    PayrollBreakdownKind.overtime =>
      '${(s.overtimeMinutesMonth / 60).toStringAsFixed(1)} ${context.tr('h')} × ${hidden ? '••' : s.hourlyRate.toStringAsFixed(0)} ${s.currency} = +${money(s.overtimePayMonth)}',
    PayrollBreakdownKind.lateness =>
      '${s.lateCountMonth} ${context.tr('days')} · ${s.lateMinutesMonth} ${context.tr('min')} = -${money(s.lateDeductionMonth)}',
    _ =>
      '${s.absentDaysMonth} ${context.tr('days')} × ${money(dailyRate)} = -${money(s.absenceDeductionMonth)}',
  };
}

List<AttendanceRecordApi> filterBreakdownRecords(
  PayrollBreakdownKind kind,
  List<AttendanceRecordApi> all,
) {
  final list = all
      .where(
        (r) => switch (kind) {
          PayrollBreakdownKind.overtime => r.overtimeMinutes > 0,
          PayrollBreakdownKind.lateness => r.minutesLate > 0,
          _ => (r.dayStatus ?? '').toUpperCase() == 'ABSENT',
        },
      )
      .toList();
  list.sort((a, b) => b.clockInAt.compareTo(a.clockInAt));
  return list;
}

String breakdownDate(AttendanceRecordApi r) =>
    r.operationalDate ?? r.clockInAt.toIso8601String().substring(0, 10);

String breakdownValue(
  BuildContext context, {
  required PayrollBreakdownKind kind,
  required AttendanceRecordApi record,
  required EmployeeDashboardSummary s,
  required bool hidden,
}) {
  if (kind == PayrollBreakdownKind.overtime) {
    final h = record.overtimeMinutes / 60;
    final pay = h * s.hourlyRate;
    final pText = hidden
        ? '••••••'
        : '+${pay.toStringAsFixed(2)} ${s.currency}';
    return '${h.toStringAsFixed(1)} ${context.tr('h')} · $pText';
  }
  if (kind == PayrollBreakdownKind.lateness) {
    return '${record.minutesLate} ${context.tr('min')}';
  }
  return context.tr('Absent');
}

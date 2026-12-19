import 'package:shiftly/features/reports/data/attendance_export_rows.dart';
import 'package:shiftly/features/reports/data/report_export_context.dart';
import 'package:shiftly/features/reports/domain/attendance_report.dart';
import 'package:shiftly/features/reports/domain/report_export.dart';

export 'package:shiftly/features/reports/data/report_export_context.dart';

class ExportSheetData {
  ExportSheetData(ReportReportContext ctx)
    : strings = ctx.strings,
      basename =
          'attendance_${ctx.report.range.startKey}_${ctx.report.range.endKey}'
          '${ctx.employeeId == null ? '' : '_employee'}',
      rows = ctx.report.rowsFor(ctx.employeeId),
      totals = ReportEmployeeRow(
        ReportEmployee('', ctx.strings.text('Total')),
        ctx.report.totalsFor(ctx.employeeId),
      ),
      details = buildExportDetailRows(ctx.report, ctx.employeeId, ctx.strings),
      metadata = buildExportMetadataRows(
        ctx.report,
        ctx.employeeId,
        ctx.strings,
      );

  final ReportLabels strings;
  final String basename;
  final List<ReportEmployeeRow> rows;
  final ReportEmployeeRow totals;
  final List<List<Object>> details, metadata;

  static const summaryHeaders = [
    'Employee', 'Attendance days', 'Approved records', 'Pending records',
    'Rejected records', 'Open records', 'Late records', 'Late hours',
    'Worked hours', 'Extra shift hours', 'Schedule excess hours',
    'Hourly rate', 'Base pay', 'Overtime pay', 'Bonuses',
    'Salary advances', 'Deductions', 'Net payable',
  ];

  static const detailHeaders = [
    'Employee', 'Clock in', 'Clock out', 'Review status', 'Shift kind',
    'Late hours', 'Worked hours', 'Overtime hours', 'Saved schedule',
    'Schedule exception reason',
  ];

  static List<Object> summaryRow(ReportEmployeeRow row) {
    final m = row.metrics;
    return [
      row.employee.name, m.attendanceDays, m.approved, m.pending,
      m.rejected, m.open, m.late, m.lateMinutes / 60,
      m.workMinutes / 60, m.extraMinutes / 60, m.excessMinutes / 60,
      row.hourlyRate, row.basePay, row.overtimePay, row.bonuses,
      row.advances, row.deductions, row.netPay,
    ];
  }

  List<Object> get summaryTotalsRow {
    final m = totals.metrics;
    double sum(double Function(ReportEmployeeRow) fn) =>
        rows.fold(0.0, (a, r) => a + fn(r));
    return [
      totals.employee.name, m.attendanceDays, m.approved, m.pending,
      m.rejected, m.open, m.late, m.lateMinutes / 60,
      m.workMinutes / 60, m.extraMinutes / 60, m.excessMinutes / 60,
      0.0, sum((r) => r.basePay), sum((r) => r.overtimePay),
      sum((r) => r.bonuses), sum((r) => r.advances),
      sum((r) => r.deductions), sum((r) => r.netPay),
    ];
  }

  List<List<Object>> get summaryRows => rows.map(summaryRow).toList();
}

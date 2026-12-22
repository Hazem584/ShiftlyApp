import 'package:shiftly/features/attendance/domain/entities/attendance_record_api.dart';
import 'package:shiftly/features/dashboard/domain/entities/employee_dashboard_summary.dart';
import 'package:shiftly/features/payroll/domain/payroll_models.dart';
import 'package:shiftly/features/reports/domain/report_metrics.dart';
import 'package:shiftly/features/reports/domain/report_metrics_calculator.dart';
import 'package:shiftly/features/reports/domain/report_range.dart';

export 'package:shiftly/features/reports/domain/attendance_report_repository.dart';
export 'package:shiftly/features/reports/domain/report_metrics.dart';
export 'package:shiftly/features/reports/domain/report_range.dart';

class AttendanceReport {
  AttendanceReport({
    required this.workspaceId,
    required this.workspaceName,
    required this.timezone,
    required this.range,
    required this.generatedAt,
    required List<ReportEmployee> employees,
    required List<AttendanceRecordApi> records,
    this.payrollDays,
    this.monthlyPayroll = const {},
    this.policy = const WorkspacePayrollPolicy(),
    this.payrollLedger,
  }) : employees = List.unmodifiable(employees),
       records = List.unmodifiable(records);

  final String workspaceId, workspaceName, timezone;
  final ReportRange range;
  final DateTime generatedAt;
  final List<ReportEmployee> employees;
  final List<AttendanceRecordApi> records;
  final Map<String, ({int absent, int leave})>? payrollDays;
  final Map<String, EmployeeDashboardSummary> monthlyPayroll;
  final WorkspacePayrollPolicy policy;
  final Map<String, ({double advances, double bonuses, double penalties})>?
  payrollLedger;

  List<AttendanceRecordApi> recordsFor(String? employeeId) => employeeId == null
      ? records
      : records
            .where((r) => r.employeeMembershipId == employeeId)
            .toList(growable: false);

  List<ReportEmployeeRow> rowsFor(String? employeeId) {
    if (employeeId == null) return _rows;
    final row = _byId[employeeId];
    return row == null ? const [] : [row];
  }

  late final _byId = {for (final row in _rows) row.employee.id: row};
  late final List<ReportEmployeeRow> _rows = List.unmodifiable(
    employees.map(
      (e) => ReportEmployeeRow(
        e,
        _employeeMetrics[e.id] ?? const ReportMetrics(),
        payrollDays: payrollDays == null
            ? null
            : payrollDays![e.id] ?? (absent: 0, leave: 0),
        policy: policy,
        ledger: payrollLedger?[e.id],
        monthly: monthlyPayroll[e.id],
        fullMonth:
            range.start.day == 1 &&
            range.end ==
                DateTime.utc(range.start.year, range.start.month + 1, 0),
      ),
    ),
  );

  late final Map<String, ReportMetrics> _employeeMetrics = _buildMetrics();

  Map<String, ReportMetrics> _buildMetrics() {
    final grouped = <String, List<AttendanceRecordApi>>{};
    for (final r in records) {
      grouped.putIfAbsent(r.employeeMembershipId, () => []).add(r);
    }
    return grouped.map(
      (id, values) => MapEntry(id, calculateEmployeeMetrics(values, timezone)),
    );
  }

  ReportMetrics totalsFor(String? employeeId) => employeeId == null
      ? _totals
      : _byId[employeeId]?.metrics ?? const ReportMetrics();
  late final _totals = _rows.fold(
    const ReportMetrics(),
    (sum, row) => sum + row.metrics,
  );
}

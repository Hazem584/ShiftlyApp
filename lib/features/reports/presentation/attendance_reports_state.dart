import 'package:shiftly/core/error/failure.dart';
import 'package:shiftly/core/session/feature_scope.dart';
import 'package:shiftly/features/reports/domain/attendance_report.dart';

class AttendanceReportsState {
  const AttendanceReportsState({
    this.range,
    this.period = ReportPeriod.monthly,
    this.report,
    this.employeeId,
    this.loading = false,
    this.failure,
  });

  final ReportRange? range;
  final ReportPeriod period;
  final AttendanceReport? report;
  final String? employeeId;
  final bool loading;
  final Failure? failure;

  AttendanceReportsState pending(ReportRange next, ReportPeriod selected) =>
      AttendanceReportsState(
        range: next,
        period: selected,
        employeeId: employeeId,
        loading: true,
        report: range?.startKey == next.startKey && range?.endKey == next.endKey
            ? report
            : null,
      );

  AttendanceReportsState loaded(AttendanceReport result) =>
      AttendanceReportsState(
        range: range,
        period: period,
        report: result,
        employeeId: result.employees.any((e) => e.id == employeeId)
            ? employeeId
            : null,
      );

  bool showsPeriod(ReportPeriod selected, ReportRange next) =>
      report != null && period == selected && range?.startKey == next.startKey;
  bool isLoadingRange(ReportPeriod selected, ReportRange next) =>
      loading &&
      selected == period &&
      next.startKey == range?.startKey &&
      next.endKey == range?.endKey;
  bool acceptsEmployee(String? id) =>
      !loading &&
      report != null &&
      (id == null || report!.employees.any((e) => e.id == id));

  AttendanceReportsState copyWithEmployee(String? id) => AttendanceReportsState(
    range: range,
    period: period,
    report: report,
    employeeId: id,
  );

  AttendanceReportsState invalidated() => AttendanceReportsState(
    range: range,
    period: period,
    employeeId: employeeId,
    failure: const Failure(message: 'Attendance changed. Refresh the report.'),
  );
}

void validateAttendanceReportScope(
  AttendanceReport r,
  FeatureSessionScope s,
  ReportRange range,
) {
  if (r.workspaceId != s.workspaceId ||
      r.timezone != s.timezone ||
      r.range.startKey != range.startKey ||
      r.range.endKey != range.endKey) {
    throw const FormatException('Invalid report scope');
  }
}

Future<AttendanceReport> fetchScopedReport(
  AttendanceReportRepository repository,
  FeatureSessionScope scope,
  ReportRange range,
  bool Function() current,
) async {
  final report = await repository.load(
    workspaceId: scope.workspaceId,
    workspaceName: scope.workspaceName,
    timezone: scope.timezone,
    range: range,
    isCurrent: current,
  );
  if (!current()) throw StateError('Stale report');
  validateAttendanceReportScope(report, scope, range);
  return report;
}

import 'package:dio/dio.dart';
import 'package:shiftly/features/attendance/domain/repositories/attendance_calendar_repository.dart';
import 'package:shiftly/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:shiftly/features/employees/domain/repositories/employee_repository.dart';
import 'package:shiftly/features/payroll/domain/payroll_repository.dart';
import 'package:shiftly/features/reports/data/report_data_fetchers.dart';
import 'package:shiftly/features/reports/domain/attendance_report.dart';

import 'report_attendance_window.dart';
import 'report_ledger.dart';
import 'report_monthly_payroll_source.dart';
import 'report_payroll_days.dart';
import 'report_preparation.dart';

class ApiAttendanceReportRepository implements AttendanceReportRepository {
  ApiAttendanceReportRepository(
    this._attendance,
    this._employees, {
    DateTime Function()? now,
    this.calendar,
    this.payroll,
    this.dio,
    this.ledgerClient,
  }) : _now = now ?? DateTime.now;

  final AttendanceRepository _attendance;
  final EmployeeRepository _employees;
  final DateTime Function() _now;
  final AttendanceCalendarRepository? calendar;
  final PayrollRepository? payroll;
  final Dio? dio, ledgerClient;

  @override
  Future<AttendanceReport> load({
    required String workspaceId,
    required String workspaceName,
    required String timezone,
    required ReportRange range,
    required bool Function() isCurrent,
  }) async {
    final calendar = this.calendar;
    final inputs = await Future.wait<Object>([
      loadAttendanceWindow(
        _attendance,
        calendar,
        workspaceId,
        timezone,
        range,
        isCurrent,
      ),
      fetchAllReportEmployees(_employees, workspaceId, isCurrent),
    ]);
    final window = inputs.first as ReportWindow;
    final employees = inputs.last as List<ReportEmployee>;
    ReportPageValidator.checkCurrent(isCurrent);
    final (payrollDays, payrollBundle, monthlyPayroll) = await (
      calendar != null && employees.any((e) => e.monthlySalary != null)
          ? fetchReportPayrollDays(
              calendar,
              workspaceId,
              timezone,
              range,
              isCurrent,
              window.shared,
            )
          : Future<Map<String, ({int absent, int leave})>?>.value(null),
      loadReportLedger(payroll, ledgerClient, workspaceId, range),
      fetchMonthlyReportPayroll(
        dio,
        workspaceId,
        range,
        employees,
        isCurrent,
        includePartial: true,
      ),
    ).wait;
    ReportPageValidator.checkCurrent(isCurrent);
    final report = await prepareAttendanceReport(
      ReportPreparation(
        workspaceId: workspaceId,
        workspaceName: workspaceName,
        timezone: timezone,
        range: range,
        generatedAt: _now().toUtc(),
        employees: employees,
        records: window.records,
        payrollDays: payrollDays,
        monthlyPayroll: monthlyPayroll,
        policy: payrollBundle?.policy ?? const WorkspacePayrollPolicy(),
        payrollLedger: payrollBundle?.totals,
      ),
    );
    ReportPageValidator.checkCurrent(isCurrent);
    return report;
  }
}

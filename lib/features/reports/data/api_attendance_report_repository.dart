import 'package:dio/dio.dart';
import 'package:shiftly/features/attendance/domain/repositories/attendance_calendar_repository.dart';
import 'package:shiftly/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:shiftly/features/employees/domain/repositories/employee_repository.dart';
import 'package:shiftly/features/payroll/domain/payroll_repository.dart';
import 'package:shiftly/features/reports/data/report_data_fetchers.dart';
import 'package:shiftly/features/reports/domain/attendance_report.dart';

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
  }) : _now = now ?? DateTime.now;

  final AttendanceRepository _attendance;
  final EmployeeRepository _employees;
  final DateTime Function() _now;
  final AttendanceCalendarRepository? calendar;
  final PayrollRepository? payroll;
  final Dio? dio;

  @override
  Future<AttendanceReport> load({
    required String workspaceId,
    required String workspaceName,
    required String timezone,
    required ReportRange range,
    required bool Function() isCurrent,
  }) async {
    final bounds = range.utcBounds(timezone);
    final records = await fetchAllReportAttendance(
      _attendance,
      workspaceId,
      bounds,
      isCurrent,
    );
    final employees = await fetchAllReportEmployees(
      _employees,
      workspaceId,
      isCurrent,
    );
    ReportPageValidator.checkCurrent(isCurrent);
    final calendar = this.calendar;
    final payrollDays =
        calendar != null && employees.any((e) => e.monthlySalary != null)
        ? await fetchReportPayrollDays(
            calendar,
            workspaceId,
            timezone,
            range,
            isCurrent,
          )
        : null;
    ReportPageValidator.checkCurrent(isCurrent);
    final payrollRepo = payroll;
    PayrollEntriesBundle? payrollBundle;
    if (payrollRepo != null) {
      payrollBundle = await payrollRepo.listEntries(
        workspaceId,
        from: range.startKey,
        to: range.endKey,
      );
      ReportPageValidator.checkCurrent(isCurrent);
    }
    final monthlyPayroll = await fetchMonthlyReportPayroll(
      dio,
      workspaceId,
      range,
      employees,
      isCurrent,
    );
    ReportPageValidator.checkCurrent(isCurrent);
    final report = await prepareAttendanceReport(
      ReportPreparation(
        workspaceId: workspaceId,
        workspaceName: workspaceName,
        timezone: timezone,
        range: range,
        generatedAt: _now().toUtc(),
        employees: employees,
        records: records,
        payrollDays: payrollDays,
        monthlyPayroll: monthlyPayroll,
        policy: payrollBundle?.policy ?? const WorkspacePayrollPolicy(),
        payrollLedger: payrollBundle?.totalsByEmployee(),
      ),
    );
    ReportPageValidator.checkCurrent(isCurrent);
    return report;
  }
}

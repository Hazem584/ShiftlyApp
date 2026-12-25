import 'dart:math' as math;

import 'package:shiftly/core/models/employee_role.dart';
import 'package:shiftly/features/employees/domain/repositories/employee_repository.dart';
import 'package:shiftly/features/reports/data/report_page_batch.dart';
import 'package:shiftly/features/reports/data/report_page_validator.dart';
import 'package:shiftly/features/reports/domain/attendance_report.dart';

Future<List<ReportEmployee>> fetchAllReportEmployees(
  EmployeeRepository repo,
  String workspaceId,
  bool Function() isCurrent,
) async {
  Future<EmployeePage> loadPage(int page) => repo.listEmployees(
    workspaceId: workspaceId,
    page: page,
    limit: ReportPageValidator.limit,
  );
  ReportPageValidator.checkCurrent(isCurrent);
  final first = await loadPage(1);
  ReportPageValidator.checkCurrent(isCurrent);
  ReportPageValidator.checkPage(
    1,
    first.page,
    first.limit,
    first.total,
    first.totalPages,
    first.data.length,
    null,
  );
  final pages = [
    first,
    ...await fetchRemainingPages(
      math.min(first.totalPages, ReportPageValidator.maxPages),
      loadPage,
      isCurrent,
    ),
  ];
  final employees = <String, ReportEmployee>{};
  final ids = <String>{};
  for (var i = 0; i < pages.length; i++) {
    final res = pages[i];
    if (i > 0) {
      ReportPageValidator.checkPage(
        i + 1,
        res.page,
        res.limit,
        res.total,
        res.totalPages,
        res.data.length,
        first.total,
      );
    }
    for (final emp in res.data) {
      if (!ids.add(emp.id)) throw ReportPageValidator.changed();
      if (emp.role == EmployeeRole.employee) {
        employees[emp.id] = ReportEmployee(
          emp.id,
          emp.displayName,
          payType: emp.payType,
          monthlySalary: emp.monthlySalary,
          configuredDailyRate: emp.configuredDailyRate,
          weeklySalary: emp.weeklySalary,
          weeklyWorkDays: emp.weeklyWorkDays,
          standardShiftHours: emp.standardShiftHours,
          hourlyRate: emp.hourlyRate,
          payrollWorkDays: emp.payrollWorkDays,
        );
      }
    }
  }
  if (ids.length != first.total) throw ReportPageValidator.changed();
  return employees.values.toList();
}

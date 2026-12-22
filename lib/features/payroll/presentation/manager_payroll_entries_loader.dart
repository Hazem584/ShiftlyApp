import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/models/employee_role.dart';
import 'package:shiftly/features/employees/domain/repositories/employee_repository.dart';
import 'package:shiftly/features/payroll/domain/payroll_repository.dart';

Future<(PayrollEntriesBundle?, List<(String, String)>)>
loadManagerPayrollEntries({
  required String workspaceId,
  required List<(String, String)> existingEmployees,
  String? employeeId,
  String? from,
  String? to,
}) async {
  if (!getIt.isRegistered<PayrollRepository>()) {
    return (null, existingEmployees);
  }
  final bundle = await getIt<PayrollRepository>().listEntries(
    workspaceId,
    employeeMembershipId: employeeId,
    from: from,
    to: to,
  );
  var employees = existingEmployees;
  if (employeeId == null &&
      employees.isEmpty &&
      getIt.isRegistered<EmployeeRepository>()) {
    final page = await getIt<EmployeeRepository>().listEmployees(
      workspaceId: workspaceId,
      page: 1,
      limit: 100,
    );
    employees = page.data
        .where((e) => e.role == EmployeeRole.employee)
        .map((e) => (e.id, e.displayName))
        .toList();
  }
  return (bundle, employees);
}

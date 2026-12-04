import 'package:shiftly/core/models/employee.dart';
import 'package:shiftly/core/network/api_endpoints.dart';
import 'package:shiftly/features/employees/data/api_workforce_base.dart';
import 'package:shiftly/features/employees/data/workforce_entity_mapper.dart';
import 'package:shiftly/features/employees/data/workforce_json_parser.dart';

mixin ApiEmployeeMutationsMixin on ApiWorkforceBase {
  Future<Employee> updateCompensation({
    required String workspaceId,
    required String membershipId,
    double? monthlySalary,
    double? hourlyRate,
    int? payrollWorkDays,
  }) => request(() async {
    final url = ApiEndpoints.employee(workspaceId, membershipId);
    final data = <String, Object?>{
      'monthlySalary': monthlySalary,
      'hourlyRate': hourlyRate,
      'payrollWorkDays': ?payrollWorkDays,
    };
    return parseEmployee(
      asJsonMap((await dio.patch<Object?>(url, data: data)).data),
    );
  });

  Future<Employee> updateEmployeeRoleAndDepartment({
    required String workspaceId,
    required String membershipId,
    String? role,
    String? departmentId,
    bool updateDepartment = false,
  }) => request(() async {
    final url = ApiEndpoints.employee(workspaceId, membershipId);
    final data = <String, Object?>{
      'role': ?role,
      if (updateDepartment) 'departmentId': departmentId,
    };
    return parseEmployee(
      asJsonMap((await dio.patch<Object?>(url, data: data)).data),
    );
  });
}

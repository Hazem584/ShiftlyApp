import 'package:shiftly/core/models/employee.dart';
import 'package:shiftly/core/models/shift.dart';
import 'package:shiftly/core/models/work_location.dart';
import 'package:shiftly/core/network/api_endpoints.dart';
import 'package:shiftly/features/employees/data/api_invitation_mixin.dart';
import 'package:shiftly/features/employees/data/api_workforce_base.dart';
import 'package:shiftly/features/employees/data/workforce_entity_mapper.dart';
import 'package:shiftly/features/employees/data/workforce_json_parser.dart';
import 'package:shiftly/features/employees/domain/repositories/employee_repository.dart';

import 'employee_page_parser.dart';

class ApiWorkforceRepository extends ApiWorkforceBase
    with ApiInvitationMixin
    implements EmployeeRepository {
  ApiWorkforceRepository(super.dio);

  @override
  Future<EmployeePage> listEmployees({
    required String workspaceId,
    String search = '',
    EmployeeStatusFilter? status,
    EmployeeAttendanceFilter? attendance,
    int page = 1,
    int limit = 20,
  }) => request(() async {
    final q = search.trim();
    final res = await dio.get<Object?>(
      ApiEndpoints.employees(workspaceId),
      queryParameters: <String, Object?>{
        'page': page,
        'limit': limit,
        if (q.isNotEmpty) 'search': q,
        if (status != null) 'status': employeeStatusValue(status),
        if (attendance != null)
          'attendance': employeeAttendanceFilterValue(attendance),
      },
    );
    return parseEmployeePage(asJsonMap(res.data));
  });

  @override
  Future<Employee> getWorkspaceEmployee({
    required String workspaceId,
    required String membershipId,
  }) => request(() async {
    final response = await dio.get<Object?>(
      ApiEndpoints.employee(workspaceId, membershipId),
    );
    return parseEmployee(asJsonMap(response.data));
  });

  @override
  Future<Employee> setEmployeeStatus({
    required String workspaceId,
    required String membershipId,
    required EmployeeStatusFilter status,
  }) => request(() async {
    final response = await dio.patch<Object?>(
      ApiEndpoints.employee(workspaceId, membershipId),
      data: {'status': employeeStatusValue(status)},
    );
    return parseEmployee(asJsonMap(response.data));
  });

  @override
  Future<Employee> updateCompensation({
    required String workspaceId,
    required String membershipId,
    PayType? payType,
    double? monthlySalary,
    double? dailyRate,
    double? weeklySalary,
    int? weeklyWorkDays,
    double? standardShiftHours,
    double? hourlyRate,
    int? payrollWorkDays,
  }) => request(() async {
    final res = await dio.patch<Object?>(
      ApiEndpoints.employee(workspaceId, membershipId),
      data: {
        if (payType != null) 'payType': payTypeApiValue(payType),
        'monthlySalary': monthlySalary,
        'dailyRate': dailyRate,
        'weeklySalary': weeklySalary,
        'weeklyWorkDays': ?weeklyWorkDays,
        'standardShiftHours': ?standardShiftHours,
        'hourlyRate': hourlyRate,
        'payrollWorkDays': ?payrollWorkDays,
      },
    );
    return parseEmployee(asJsonMap(res.data));
  });

  @override
  Future<List<Employee>> getEmployees({String query = ''}) async =>
      throw UnsupportedError('A workspace scope is required');
  @override
  Future<Employee?> getEmployee(String id) async =>
      throw UnsupportedError('A workspace scope is required');
  @override
  Future<void> addEmployee(Employee employee) async =>
      throw UnsupportedError('Employees are created through invitations');
  @override
  List<Shift> get availableShifts => const [];
  @override
  List<WorkLocation> get availableLocations => const [];
}

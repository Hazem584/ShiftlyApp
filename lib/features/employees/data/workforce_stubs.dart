import 'package:shiftly/core/models/employee.dart';
import 'package:shiftly/core/models/shift.dart';
import 'package:shiftly/core/models/work_location.dart';

mixin WorkforceStubs {
  Future<List<Employee>> getEmployees({String query = ''}) async =>
      throw UnsupportedError('A workspace scope is required');
  Future<Employee?> getEmployee(String id) async =>
      throw UnsupportedError('A workspace scope is required');
  Future<void> addEmployee(Employee employee) async =>
      throw UnsupportedError('Employees are created through invitations');
  List<Shift> get availableShifts => const [];
  List<WorkLocation> get availableLocations => const [];
}

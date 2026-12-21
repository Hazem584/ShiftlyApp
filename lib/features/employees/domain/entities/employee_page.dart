import 'package:shiftly/core/models/employee.dart';
import 'package:shiftly/features/employees/domain/entities/employee_team_summary.dart';

class EmployeePage {
  const EmployeePage({
    required this.data,
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPages,
    this.summary = const EmployeeTeamSummary(),
  });

  final List<Employee> data;
  final int page;
  final int limit;
  final int total;
  final int totalPages;
  final EmployeeTeamSummary summary;
}

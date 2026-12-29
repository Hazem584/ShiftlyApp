import 'package:shiftly/core/models/employee.dart';

import 'repositories/employee_repository.dart';

Future<List<Employee>> directory(
  EmployeeRepository repo,
  String ws,
  String query,
  bool Function() current,
) async {
  final employees = <String, Employee>{};
  for (var i = 1; current(); i++) {
    final result = await repo.listEmployees(
      workspaceId: ws,
      search: query,
      page: i,
      limit: 100,
    );
    for (final e in result.data) {
      employees[e.id] = e;
    }
    if (i >= result.totalPages || result.data.isEmpty) break;
  }
  return employees.values.toList();
}

List<Employee> teamView(List<Employee> list, String order, String filter) {
  final result = list
      .where(
        (e) => switch (filter) {
          'Working now' => e.today?.start != null,
          'Late' => e.attendanceStatus == AttendanceStatus.late,
          'On break' => e.today?.paused == true,
          'On leave' => e.today?.status == 'ON_LEAVE',
          'Inactive' => e.employmentStatus == EmploymentStatus.suspended,
          'Active' => e.employmentStatus == EmploymentStatus.active,
          _ => true,
        },
      )
      .toList();
  String field(Employee e) => switch (order) {
    'Attendance' => e.today?.status ?? e.attendanceStatus.name,
    'Late first' => e.attendanceStatus == AttendanceStatus.late ? '0' : '1',
    'Shift start' => e.today?.start?.toUtc().toIso8601String() ?? 'z',
    _ => e.displayName.toLowerCase(),
  };
  result.sort((a, b) {
    final r = field(a).compareTo(field(b));
    return r == 0 ? a.displayName.compareTo(b.displayName) : r;
  });
  return result;
}

String teamCsv(Iterable<Employee> rows) {
  String safe(String v) {
    final prefix = RegExp(r'^[\s]*[=+@\-]|^[\t\r\n]').hasMatch(v) ? "'" : "";
    return '"$prefix${v.replaceAll('"', '""')}"';
  }

  return [
    'Name,Job,Email,Phone,Status,Attendance',
    for (final e in rows)
      [
        e.displayName,
        e.jobTitle ?? '',
        e.email ?? '',
        e.phone ?? '',
        e.employmentStatus.name,
        e.today?.status ?? e.attendanceStatus.name,
      ].map(safe).join(','),
  ].join('\r\n');
}

const orders = ['Name', 'Late first', 'Attendance', 'Shift start'];
const filters = [
  'All',
  'Active',
  'Working now',
  'On break',
  'Late',
  'On leave',
  'Inactive',
];

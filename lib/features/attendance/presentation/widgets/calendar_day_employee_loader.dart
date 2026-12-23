import 'package:shiftly/core/models/employee.dart';

import 'calendar_day_employee_action_dialog.dart';

Future<List<Employee>> loadDayEmployees(
  CalendarDayEmployeeActionDialog widget,
) async {
  final page = await widget.employeeRepository.listEmployees(
    workspaceId: widget.workspaceId,
    limit: 100,
  );
  final list = page.data.where((e) => e.role == EmployeeRole.employee).toList();
  return list;
}

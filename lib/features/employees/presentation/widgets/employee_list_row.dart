import 'package:flutter/material.dart';
import 'package:shiftly/core/models/employee.dart';
import 'package:shiftly/core/widgets/motion_entry.dart';
import 'package:shiftly/features/employees/presentation/widgets/employee_list_employee_card.dart';

Widget buildEmployeeListRow(List<Employee> employees, int index, int columns) {
  if (columns == 1) {
    if (index >= 5) return EmployeeListEmployeeCard(employee: employees[index]);
    return MotionEntry(
      key: ValueKey(employees[index].id),
      order: index,
      child: EmployeeListEmployeeCard(employee: employees[index]),
    );
  }
  return Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(child: EmployeeListEmployeeCard(employee: employees[index * 2])),
      const SizedBox(width: 16),
      Expanded(
        child: index * 2 + 1 < employees.length
            ? EmployeeListEmployeeCard(employee: employees[index * 2 + 1])
            : const SizedBox.shrink(),
      ),
    ],
  );
}

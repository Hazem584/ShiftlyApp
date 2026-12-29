import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/models/employee.dart';
import 'package:shiftly/features/employees/presentation/widgets/employee_attendance_pill.dart';
import 'package:shiftly/features/employees/presentation/widgets/employee_status_badge.dart';

import 'team_actions.dart';

class EmployeesDataTable extends StatelessWidget {
  const EmployeesDataTable({
    required this.employees,
    this.selectedEmployeeId,
    this.onSelect,
    super.key,
  });
  final List<Employee> employees;
  final String? selectedEmployeeId;
  final ValueChanged<Employee>? onSelect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.fromLTRB(18, 4, 18, 12),
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: constraints.maxWidth),
            child: DataTable(
              showCheckboxColumn: false,
              columns: [
                DataColumn(label: Text(context.tr('Employee'))),
                DataColumn(label: Text(context.tr('Job title'))),
                DataColumn(label: Text(context.tr('Phone'))),
                DataColumn(label: Text(context.tr('Status'))),
                DataColumn(label: Text(context.tr('Attendance'))),
                DataColumn(label: Text(context.tr('Salary'))),
              ],
              rows: [
                for (final emp in employees)
                  DataRow(
                    selected: emp.id == selectedEmployeeId,
                    onSelectChanged: (_) => onSelect != null
                        ? onSelect!(emp)
                        : context.push('/employees/${emp.id}'),
                    cells: [
                      DataCell(
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircleAvatar(
                              radius: 15,
                              child: Text(
                                emp.initials,
                                style: theme.textTheme.labelSmall,
                              ),
                            ),
                            const SizedBox(width: 10),
                            quickActions(context, emp),
                            Text(
                              emp.displayName,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      DataCell(Text(emp.displayJobTitle)),
                      DataCell(Text(emp.displayPhone)),
                      DataCell(
                        EmployeeStatusBadge(status: emp.employmentStatus),
                      ),
                      DataCell(EmployeeAttendancePill(employee: emp)),
                      DataCell(
                        Text(
                          emp.monthlySalary != null
                              ? emp.monthlySalary!.toStringAsFixed(0)
                              : (emp.hourlyRate != null
                                    ? '${emp.hourlyRate!.toStringAsFixed(1)}/h'
                                    : '—'),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

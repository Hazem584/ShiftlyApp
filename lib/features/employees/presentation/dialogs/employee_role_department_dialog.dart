import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/models/employee.dart';
import 'package:shiftly/features/departments/domain/department_models.dart';

class EmployeeRoleDepartmentResult {
  const EmployeeRoleDepartmentResult({
    required this.role,
    required this.departmentId,
  });
  final String role;
  final String? departmentId;
}

Future<EmployeeRoleDepartmentResult?> showEmployeeRoleDepartmentDialog(
  BuildContext context, {
  required Employee employee,
  required List<DepartmentModel> departments,
  required bool isOwnerManager,
}) {
  final availableRoles = [
    if (isOwnerManager) 'HR',
    'TEAM_LEADER',
    'EMPLOYEE',
  ];
  var selectedRole = employee.role == EmployeeRole.unknown
      ? 'EMPLOYEE'
      : employee.role.apiValue;
  if (!availableRoles.contains(selectedRole)) selectedRole = 'EMPLOYEE';
  var selectedDeptId = departments.any((d) => d.id == employee.departmentId)
      ? employee.departmentId
      : null;

  return showDialog<EmployeeRoleDepartmentResult>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setDialogState) => AlertDialog(
        title: Text(ctx.tr('Edit role & department')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              initialValue: selectedRole,
              isExpanded: true,
              decoration: InputDecoration(labelText: ctx.tr('Role')),
              items: [
                for (final roleKey in availableRoles)
                  DropdownMenuItem(
                    value: roleKey,
                    child: Text(
                      ctx.tr(switch (roleKey) {
                        'HR' => 'HR',
                        'TEAM_LEADER' => 'Team Leader',
                        _ => 'Employee',
                      }),
                    ),
                  ),
              ],
              onChanged: (val) {
                if (val != null) setDialogState(() => selectedRole = val);
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String?>(
              initialValue: selectedDeptId,
              isExpanded: true,
              decoration: InputDecoration(labelText: ctx.tr('Department')),
              items: [
                DropdownMenuItem<String?>(
                  value: null,
                  child: Text(ctx.tr('Unassigned')),
                ),
                for (final dept in departments)
                  DropdownMenuItem<String?>(
                    value: dept.id,
                    child: Text(dept.name),
                  ),
              ],
              onChanged: (val) => setDialogState(() => selectedDeptId = val),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: Text(ctx.tr('Cancel'))),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(EmployeeRoleDepartmentResult(role: selectedRole, departmentId: selectedDeptId)),
            child: Text(ctx.tr('Save')),
          ),
        ],
      ),
    ),
  );
}

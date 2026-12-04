import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/models/employee.dart';
import 'package:shiftly/features/departments/domain/department_models.dart';

Future<List<String>?> showDepartmentAssignMembersSheet(
  BuildContext context, {
  required DepartmentModel department,
  required List<Employee> employees,
}) async {
  final selected = employees
      .where((e) => e.departmentId == department.id)
      .map((e) => e.id)
      .toSet();

  final confirmed = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSheetState) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.65,
        maxChildSize: 0.9,
        builder: (_, scrollCtrl) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${ctx.tr('Assign members')} · ${department.name}',
                      style: Theme.of(ctx).textTheme.titleMedium,
                    ),
                  ),
                  FilledButton(
                    onPressed: () => Navigator.of(ctx).pop(true),
                    child: Text(ctx.tr('Save')),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView.builder(
                controller: scrollCtrl,
                itemCount: employees.length,
                itemBuilder: (_, index) {
                  final emp = employees[index];
                  final checked = selected.contains(emp.id);
                  return CheckboxListTile(
                    value: checked,
                    title: Text(emp.displayName),
                    subtitle: Text(
                      emp.departmentName != null
                          ? '${ctx.tr(emp.role.labelKey)} · ${emp.departmentName}'
                          : ctx.tr(emp.role.labelKey),
                    ),
                    onChanged: (val) => setSheetState(() {
                      if (val == true) {
                        selected.add(emp.id);
                      } else {
                        selected.remove(emp.id);
                      }
                    }),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    ),
  );
  return confirmed == true ? selected.toList(growable: false) : null;
}

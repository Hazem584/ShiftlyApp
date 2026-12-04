import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/models/employee.dart';
import 'package:shiftly/features/departments/domain/department_models.dart';

class DepartmentFormResult {
  const DepartmentFormResult({
    required this.name,
    required this.description,
    required this.leaderMembershipId,
  });
  final String name;
  final String description;
  final String? leaderMembershipId;
}

Future<DepartmentFormResult?> showDepartmentFormDialog(
  BuildContext context, {
  DepartmentModel? existing,
  required List<Employee> employees,
}) {
  final nameCtrl = TextEditingController(text: existing?.name ?? '');
  final descCtrl = TextEditingController(text: existing?.description ?? '');
  var leaderId = existing?.leaderMembershipId;

  return showDialog<DepartmentFormResult>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setDialogState) => AlertDialog(
        title: Text(
          ctx.tr(existing == null ? 'Create department' : 'Edit department'),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: InputDecoration(
                  labelText: ctx.tr('Department name'),
                  hintText: ctx.tr('e.g. Inbound, Outbound, Inventory'),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descCtrl,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: ctx.tr('Description (optional)'),
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String?>(
                initialValue: leaderId,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: ctx.tr('Team Leader (optional)'),
                ),
                items: [
                  DropdownMenuItem<String?>(
                    value: null,
                    child: Text(ctx.tr('No leader assigned')),
                  ),
                  for (final emp in employees)
                    DropdownMenuItem<String?>(
                      value: emp.id,
                      child: Text(
                        '${emp.displayName} (${ctx.tr(emp.role.labelKey)})',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (value) => setDialogState(() => leaderId = value),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: Text(ctx.tr('Cancel'))),
          FilledButton(
            onPressed: () {
              final trimmed = nameCtrl.text.trim();
              if (trimmed.length >= 2) {
                Navigator.of(ctx).pop(DepartmentFormResult(name: trimmed, description: descCtrl.text.trim(), leaderMembershipId: leaderId));
              }
            },
            child: Text(ctx.tr('Save')),
          ),
        ],
      ),
    ),
  );
}

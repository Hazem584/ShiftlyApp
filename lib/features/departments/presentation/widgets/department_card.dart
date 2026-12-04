import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/departments/domain/department_models.dart';
import 'package:shiftly/features/departments/presentation/widgets/department_card_chips.dart';

class DepartmentCard extends StatelessWidget {
  const DepartmentCard({
    required this.department,
    required this.canManage,
    required this.isOwnerManager,
    required this.onEdit,
    required this.onAssignMembers,
    required this.onDelete,
    super.key,
  });

  final DepartmentModel department;
  final bool canManage;
  final bool isOwnerManager;
  final VoidCallback onEdit;
  final VoidCallback onAssignMembers;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(department.name, style: Theme.of(context).textTheme.titleMedium),
                ),
                Chip(
                  label: Text('${department.memberCount} ${context.tr('Members')}'),
                  visualDensity: VisualDensity.compact,
                ),
                if (canManage)
                  PopupMenuButton<String>(
                    onSelected: (v) {
                      if (v == 'edit') onEdit();
                      if (v == 'members') onAssignMembers();
                      if (v == 'delete') onDelete();
                    },
                    itemBuilder: (ctx) => [
                      PopupMenuItem(value: 'edit', child: Text(ctx.tr('Edit department'))),
                      PopupMenuItem(value: 'members', child: Text(ctx.tr('Assign members'))),
                      if (isOwnerManager)
                        PopupMenuItem(
                          value: 'delete',
                          child: Text(ctx.tr('Delete'), style: TextStyle(color: Theme.of(ctx).colorScheme.error)),
                        ),
                    ],
                  ),
              ],
            ),
            if (department.description != null && department.description!.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(department.description!, style: Theme.of(context).textTheme.bodySmall),
            ],
            const SizedBox(height: 10),
            DepartmentCardChips(department: department),
          ],
        ),
      ),
    );
  }
}

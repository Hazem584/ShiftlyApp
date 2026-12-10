import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/rbac/domain/entities/role_permission_entry.dart';

class RoleAccessPreviewCard extends StatelessWidget {
  const RoleAccessPreviewCard({required this.permissions, super.key});

  final Map<String, RolePermissionEntry> permissions;

  @override
  Widget build(BuildContext context) {
    final canPayroll = permissions.keys.any((k) => k.startsWith('payroll.'));
    final canSettings =
        permissions.containsKey('workspace.settings') ||
        permissions.containsKey('roles.manage');
    final deptCount = permissions.values
        .where((p) => p.scope == 'DEPARTMENT')
        .length;
    final wsCount = permissions.values
        .where((p) => p.scope == 'WORKSPACE')
        .length;

    return Card(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.tr('Access preview'),
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 6),
            Text(
              '${permissions.length} ${context.tr('permissions enabled')} · '
              '$deptCount ${context.tr('Department')} · '
              '$wsCount ${context.tr('All company')}',
            ),
            const SizedBox(height: 4),
            Text(
              canPayroll
                  ? context.tr('Includes payroll access')
                  : context.tr('Payroll is hidden for this role'),
            ),
            Text(
              canSettings
                  ? context.tr('Includes organization administration')
                  : context.tr('Workspace settings are hidden'),
            ),
          ],
        ),
      ),
    );
  }
}

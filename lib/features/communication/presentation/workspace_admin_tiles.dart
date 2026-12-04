import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/departments/presentation/departments_screen.dart';
import 'package:shiftly/features/departments/presentation/role_permissions_screen.dart';

class WorkspaceAdminTiles extends StatelessWidget {
  const WorkspaceAdminTiles({
    required this.canManageDepartments,
    required this.isOwnerManager,
    super.key,
  });

  final bool canManageDepartments;
  final bool isOwnerManager;

  @override
  Widget build(BuildContext context) {
    if (!canManageDepartments && !isOwnerManager) {
      return const SizedBox.shrink();
    }
    return Column(
      children: [
        const SizedBox(height: 14),
        if (canManageDepartments)
          Card(
            child: ListTile(
              key: const Key('workspace-departments'),
              leading: const Icon(Icons.account_tree_outlined),
              title: Text(context.tr('Departments')),
              subtitle: Text(
                context.tr('Manage company departments & team leaders'),
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const DepartmentsScreen(),
                ),
              ),
            ),
          ),
        if (isOwnerManager) ...[
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              key: const Key('workspace-role-permissions'),
              leading: const Icon(Icons.admin_panel_settings_outlined),
              title: Text(context.tr('Roles & permissions')),
              subtitle: Text(
                context.tr('Customize access rules for HR & Team Leaders'),
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const RolePermissionsScreen(),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

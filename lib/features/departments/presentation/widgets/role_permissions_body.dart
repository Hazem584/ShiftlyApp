import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/departments/domain/department_models.dart';
import 'package:shiftly/features/departments/presentation/widgets/role_permissions_switches_card.dart';
import 'package:shiftly/features/departments/presentation/widgets/role_scope_card.dart';

class RolePermissionsBody extends StatelessWidget {
  const RolePermissionsBody({
    required this.selectedRole,
    required this.activeConfig,
    required this.onSelectRole,
    required this.onChangeScope,
    required this.onTogglePermission,
    super.key,
  });

  static const editableRoles = ['HR', 'TEAM_LEADER', 'EMPLOYEE'];

  final String selectedRole;
  final RolePermissionConfig? activeConfig;
  final ValueChanged<String> onSelectRole;
  final ValueChanged<String> onChangeScope;
  final void Function(String key, bool value) onTogglePermission;

  String _roleLabel(BuildContext context, String roleKey) => switch (roleKey) {
    'HR' => context.tr('HR'),
    'TEAM_LEADER' => context.tr('Team Leader'),
    'EMPLOYEE' => context.tr('Employee'),
    _ => context.tr('Manager'),
  };

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Icon(
                  Icons.admin_panel_settings_outlined,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    context.tr(
                      'Manager always keeps full access across the entire company. Customize access for each role below.',
                    ),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        SegmentedButton<String>(
          style: ButtonStyle(
            backgroundColor: WidgetStateProperty.resolveWith((s) =>
              s.contains(WidgetState.selected)
                  ? Theme.of(context).colorScheme.primaryContainer
                  : Theme.of(context).colorScheme.surface),
            foregroundColor: WidgetStateProperty.resolveWith((s) =>
              s.contains(WidgetState.selected)
                  ? Theme.of(context).colorScheme.onPrimaryContainer
                  : Theme.of(context).colorScheme.onSurface),
          ),
          segments: [
            for (final role in editableRoles)
              ButtonSegment<String>(
                value: role,
                label: Text(_roleLabel(context, role)),
              ),
          ],
          selected: {selectedRole},
          onSelectionChanged: (sel) => onSelectRole(sel.first),
        ),
        if (activeConfig != null) ...[
          const SizedBox(height: 16),
          RoleScopeCard(
            scope: activeConfig!.scope,
            locked: selectedRole == 'EMPLOYEE',
            onChanged: onChangeScope,
          ),
          const SizedBox(height: 12),
          RolePermissionsSwitchesCard(
            permissions: activeConfig!.permissions,
            onToggle: onTogglePermission,
          ),
        ],
      ],
    );
  }
}

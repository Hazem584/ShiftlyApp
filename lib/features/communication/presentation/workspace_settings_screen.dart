import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/session/session_coordinator.dart';
import 'package:shiftly/features/auth/presentation/widgets/workspace_switcher.dart';
import 'package:shiftly/features/communication/presentation/communication_actions.dart';
import 'package:shiftly/features/departments/presentation/screens/departments_hub_screen.dart';
import 'package:shiftly/features/rbac/presentation/screens/roles_studio_screen.dart';
import 'package:shiftly/features/rbac/presentation/widgets/permission_gate.dart';
import 'package:shiftly/features/workspaces/presentation/screens/workspace_activity_log_screen.dart';
import 'package:shiftly/features/workspaces/presentation/widgets/workspace_exit_tile.dart';

import 'communication_page.dart';
import 'device_notification_toggle.dart';

class WorkspaceSettingsScreen extends StatelessWidget {
  const WorkspaceSettingsScreen({super.key});

  Widget _gatedCard(
    BuildContext context, {
    required String permission,
    required bool isManager,
    required Key tileKey,
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget destination,
  }) => PermissionGate(
    permission: permission,
    fallbackManager: isManager,
    child: Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Card(
        child: ListTile(
          key: tileKey,
          leading: Icon(icon),
          title: Text(context.tr(title)),
          subtitle: Text(context.tr(subtitle)),
          onTap: () => openCommunicationPage(context, destination),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionCoordinator?>();
    final member = session?.state.activeMembership;
    final isMgr = member?.role.name == 'manager';
    return CommunicationPage(
      title: 'Workspace',
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          if (member != null)
            Card(child: ListTile(title: Text(member.workspace.name), subtitle: Text(context.tr(isMgr ? 'Manager' : 'Employee')))),
          const SizedBox(height: 14),
          Card(
            child: ListTile(
              key: const Key('switch-workspace'),
              leading: const Icon(Icons.business_outlined),
              title: Text(context.tr('Switch workspace')),
              subtitle: Text(context.tr('Your role may differ between workspaces.')),
              onTap: session == null ? null : () => showWorkspaceSwitcher(context),
            ),
          ),
          if (member != null) ...[
            _gatedCard(context, permission: 'departments.manage', isManager: isMgr, tileKey: const Key('workspace-departments'), icon: Icons.apartment_rounded, title: 'Departments', subtitle: 'Manage company departments, sub-departments, and team roles', destination: DepartmentsHubScreen(workspaceId: member.workspace.id)),
            _gatedCard(context, permission: 'roles.manage', isManager: isMgr, tileKey: const Key('workspace-roles-permissions'), icon: Icons.admin_panel_settings_outlined, title: 'Roles & permissions', subtitle: 'Manage custom roles and feature permissions', destination: RolesStudioScreen(workspaceId: member.workspace.id)),
            _gatedCard(context, permission: 'activity_log.view', isManager: isMgr, tileKey: const Key('workspace-activity-log'), icon: Icons.history_rounded, title: 'Workspace activity log', subtitle: 'Review changes to payroll, shifts, leaves, and documents', destination: WorkspaceActivityLogScreen(workspaceId: member.workspace.id)),
          ],
          const SizedBox(height: 24),
          const DeviceNotificationToggle(),
          const SizedBox(height: 12),
          const WorkspaceExitTile(),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/session/session_coordinator.dart';
import 'package:shiftly/features/auth/domain/entities/workspace_role.dart';
import 'package:shiftly/features/auth/presentation/widgets/workspace_switcher.dart';
import 'package:shiftly/features/communication/presentation/workspace_admin_tiles.dart';
import 'package:shiftly/features/workspaces/presentation/widgets/workspace_exit_tile.dart';

import 'communication_page.dart';
import 'device_notification_toggle.dart';

class WorkspaceSettingsScreen extends StatelessWidget {
  const WorkspaceSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionCoordinator?>();
    final member = session?.state.activeMembership;
    final isOwnerManager = member?.role == WorkspaceRole.manager;
    final canManageDepartments =
        isOwnerManager || (member?.myPermissions['manage_departments'] ?? false);
    final roleText = member == null
        ? ''
        : (member.departmentName != null && member.departmentName!.isNotEmpty
              ? '${context.tr(member.role.labelKey)} · ${member.departmentName}'
              : context.tr(member.role.labelKey));
    return CommunicationPage(
      title: 'Workspace',
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          if (member != null)
            Card(
              child: ListTile(
                title: Text(member.workspace.name),
                subtitle: Text(roleText),
              ),
            ),
          WorkspaceAdminTiles(
            canManageDepartments: canManageDepartments,
            isOwnerManager: isOwnerManager,
          ),
          const SizedBox(height: 14),
          Card(
            child: ListTile(
              key: const Key('switch-workspace'),
              leading: const Icon(Icons.business_outlined),
              title: Text(context.tr('Switch workspace')),
              subtitle: Text(
                context.tr('Your role may differ between workspaces.'),
              ),
              onTap: session == null ? null : () => showWorkspaceSwitcher(context),
            ),
          ),
          const SizedBox(height: 24),
          const DeviceNotificationToggle(),
          const SizedBox(height: 12),
          const WorkspaceExitTile(),
        ],
      ),
    );
  }
}

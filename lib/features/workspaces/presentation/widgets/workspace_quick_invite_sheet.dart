import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/services/toast_service.dart';
import 'package:shiftly/core/session/session_coordinator.dart';

import 'workspace_quick_invite_sheet_state.dart';

Future<void> showWorkspaceQuickInviteSheet(BuildContext context) async {
  final workspace = context
      .read<SessionCoordinator>()
      .state
      .activeMembership
      ?.workspace;
  if (workspace == null) {
    ToastService.error(context, message: 'No active workspace selected.');
    return;
  }
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => WorkspaceQuickInviteSheet(
      workspaceId: workspace.id,
      workspaceName: workspace.name,
      initialCode: workspace.code,
    ),
  );
}

class WorkspaceQuickInviteSheet extends StatefulWidget {
  const WorkspaceQuickInviteSheet({
    required this.workspaceId,
    required this.workspaceName,
    required this.initialCode,
    super.key,
  });

  final String workspaceId;
  final String workspaceName;
  final String initialCode;

  @override
  State<WorkspaceQuickInviteSheet> createState() =>
      WorkspaceQuickInviteSheetState();
}

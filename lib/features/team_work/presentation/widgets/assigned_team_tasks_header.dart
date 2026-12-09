import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import '../dialogs/assign_team_task_dialog.dart';

Widget buildAssignedTeamTasksHeader(
  BuildContext context, {
  required bool isManager,
  required String workspaceId,
  required Future<void> Function() onAssigned,
}) {
  final theme = Theme.of(context);
  return Wrap(
    spacing: 8,
    runSpacing: 4,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      if (isManager) ...[
        Icon(
          Icons.assignment_outlined,
          size: 20,
          color: theme.colorScheme.primary,
        ),
      ],
      Text(
        context.tr(isManager ? 'Team assigned tasks' : 'Assigned to you'),
        style: theme.textTheme.titleMedium,
      ),
      if (isManager)
        TextButton.icon(
          key: const Key('assign-team-task-btn'),
          label: Text(context.tr('Assign task')),
          onPressed: () async {
            if (await showAssignTeamTaskDialog(
                  context,
                  workspaceId: workspaceId,
                ) &&
                context.mounted) {
              await onAssigned();
            }
          },
          icon: const Icon(Icons.add_task_outlined),
        ),
    ],
  );
}

import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/widgets/access_screen.dart';
import 'package:shiftly/features/workspaces/domain/entities/workspace_join_link.dart';

import 'workspace_join_by_code_screen_actions.dart';

class WorkspaceJoinByCodeScreenState extends WorkspaceJoinByCodeScreenActions {
  @override
  Widget build(BuildContext context) => AccessScreen(
    title: 'Join with workspace code',
    actions: [
      FilledButton(
        key: const Key('join-workspace-by-code-submit'),
        onPressed: submitting ? null : submit,
        child: submitting
            ? const SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Text(context.tr('Join workspace')),
      ),
      TextButton(
        key: const Key('decline-join-workspace-by-code'),
        onPressed: submitting ? null : decline,
        child: Text(context.tr('Decline')),
      ),
    ],
    children: [
      Form(
        key: form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.tr(
                'Enter the workspace code or paste the invite link shared by your manager.',
              ),
            ),
            const SizedBox(height: 20),
            TextFormField(
              key: const Key('workspace-join-code-field'),
              controller: code,
              enabled: !submitting,
              textCapitalization: TextCapitalization.characters,
              autocorrect: false,
              enableSuggestions: false,
              validator: (v) => extractWorkspaceJoinCode(v ?? '').length >= 4
                  ? null
                  : context.tr('Enter a valid workspace code'),
              decoration: InputDecoration(
                labelText: context.tr('Workspace code or link'),
                prefixIcon: const Icon(Icons.qr_code_rounded),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const Key('workspace-join-job-title-field'),
              controller: jobTitle,
              enabled: !submitting,
              maxLength: 120,
              decoration: InputDecoration(
                labelText: context.tr('Job title (optional)'),
                prefixIcon: const Icon(Icons.badge_outlined),
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import 'invite_code_panel.dart';
import 'workspace_quick_invite_sheet_actions.dart';

class WorkspaceQuickInviteSheetState extends WorkspaceQuickInviteSheetActions {
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ...inviteCodePanel(
              context,
              code,
              joinUrl,
              rotating,
              () => copy(code, "Workspace code copied"),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                key: const Key('share-whatsapp-invite'),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF25D366),
                  foregroundColor: Colors.white,
                ),
                onPressed: shareWhatsApp,
                icon: const Icon(Icons.chat_outlined),
                label: Text(context.tr('Share on WhatsApp')),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => copy(joinUrl, 'Invite link copied'),
                    icon: const Icon(Icons.link_rounded, size: 18),
                    label: Text(context.tr('Copy link')),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: shareGeneric,
                    icon: const Icon(Icons.share_outlined, size: 18),
                    label: Text(context.tr('Share')),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: rotating ? null : rotateCode,
              icon: rotating
                  ? const SizedBox.square(
                      dimension: 14,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.refresh_rounded, size: 18),
              label: Text(context.tr('Generate new join code')),
            ),
          ],
        ),
      ),
    );
  }
}

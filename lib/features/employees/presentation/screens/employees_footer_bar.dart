import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/workspaces/presentation/widgets/workspace_quick_invite_sheet.dart';

class EmployeesFooterBar extends StatelessWidget {
  const EmployeesFooterBar({required this.onInvite, super.key});
  final VoidCallback onInvite;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
    child: Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            key: const Key('quick-invite-qr'),
            onPressed: () => showWorkspaceQuickInviteSheet(context),
            icon: const Icon(Icons.qr_code_2_rounded, size: 18),
            label: Text(context.tr('Quick invite & QR')),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: FilledButton(
            key: const Key('invite-employee'),
            onPressed: onInvite,
            child: Text(context.tr('Invite employee')),
          ),
        ),
      ],
    ),
  );
}

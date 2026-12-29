import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/invitations/domain/repositories/invitation_repository.dart';

import 'pending_actions.dart';

class EmployeePendingInvitations extends StatelessWidget {
  const EmployeePendingInvitations({super.key, required this.invitations});
  final List<WorkspaceInvitation> invitations;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final title = context.tr('{value1} pending invitation{value2}', {
      'value1': invitations.length.toString(),
      'value2': invitations.length == 1 ? '' : 's',
    });
    return Padding(
      key: const Key('pending-invitations'),
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 10),
      child: Material(
        color: colors.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: colors.outlineVariant.withValues(alpha: 0.6)),
        ),
        clipBehavior: Clip.antiAlias,
        child: Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * .24,
            ),
            child: SingleChildScrollView(
              child: ExpansionTile(
                tilePadding: const EdgeInsets.symmetric(horizontal: 14),
                childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
                leading: Icon(
                  Icons.mail_outline_rounded,
                  size: 20,
                  color: colors.primary,
                ),
                title: Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                children: [
                  for (final invite in invitations)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              invite.email ?? invite.jobTitle ?? '-',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                          const SizedBox(width: 8),
                          pendingActions(context, invite),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

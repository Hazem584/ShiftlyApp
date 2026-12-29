import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/invitations/domain/repositories/invitation_repository.dart';

import '../../domain/repositories/team_tools.dart';
import '../cubit/employees_cubit.dart';
import '../screens/invitation_token_dialog.dart';

Widget pendingActions(BuildContext context, WorkspaceInvitation invite) {
  if (!getIt.isRegistered<TeamTools>()) {
    return Flexible(child: Text(invite.jobTitle ?? ''));
  }
  final c = context.read<EmployeesCubit>();
  var busy = false;
  return StatefulBuilder(
    builder: (ctx, set) => PopupMenuButton<bool>(
      enabled: !busy,
      itemBuilder: (_) => [
        for (final renew in [true, false])
          PopupMenuItem(
            value: renew,
            child: Text(
              ctx.tr(renew ? 'Renew and share code' : 'Revoke invitation'),
            ),
          ),
      ],
      onSelected: (renew) async {
        final scope = c.currentScope;
        if (scope == null || busy) return;
        final ok = await showDialog<bool>(
          context: ctx,
          builder: (d) => AlertDialog(
            title: Text(
              d.tr(
                renew
                    ? 'Replace the old invitation code?'
                    : 'Revoke invitation',
              ),
            ),
            content: Text(invite.email ?? ''),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(d, false),
                child: Text(d.tr('Cancel')),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(d, true),
                child: Text(d.tr('Confirm')),
              ),
            ],
          ),
        );
        if (ok != true || !ctx.mounted || scope != c.currentScope) return;
        set(() => busy = true);
        try {
          final code = await getIt<TeamTools>().invitation(
            scope.workspaceId,
            invite.id,
            renew,
          );
          if (scope != c.currentScope || !ctx.mounted) return;
          if (code != null) await showInvitationTokenDialog(ctx, code);
          final s = c.state;
          if (!c.isClosed && s is EmployeesLoaded && scope == c.currentScope) {
            await c.load(
              query: s.query,
              status: s.status,
              attendanceFilter: s.attendanceFilter,
              refresh: true,
            );
          }
        } catch (_) {
          if (ctx.mounted) {
            ScaffoldMessenger.of(ctx).showSnackBar(
              SnackBar(
                content: Text(ctx.tr('Invitation could not be updated')),
              ),
            );
          }
        } finally {
          if (ctx.mounted) set(() => busy = false);
        }
      },
    ),
  );
}

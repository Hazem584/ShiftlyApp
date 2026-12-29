import 'package:flutter/material.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/error/api_error_parser.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import '../../domain/repositories/team_tools.dart';
import '../cubit/employees_cubit.dart';
import 'invitation_token_dialog.dart';
import 'invite_steps.dart';

Future<bool> reviewInvite(
  BuildContext ctx,
  EmployeesCubit c,
  String email,
  String title,
) async {
  final scope = c.currentScope!;
  if (duplicateInvite(ctx, c, email)) return false;
  final data = <String, dynamic>{
    'email': email,
    if (title.isNotEmpty) 'jobTitle': title,
  };
  var step = 0, saving = false;
  String? error;
  final form = GlobalKey<FormState>();
  return await showDialog<bool>(
        context: ctx,
        barrierDismissible: false,
        builder: (d) => StatefulBuilder(
          builder: (context, set) {
            Future<void> next() async {
              if (saving || c.isClosed || scope != c.currentScope) return;
              if (step == 2 && !form.currentState!.validate()) return;
              if (step < 3) {
                set(() => step++);
                return;
              }
              set(() => saving = true);
              try {
                String? token;
                await getIt<TeamTools>().inviteWithPay(
                  scope.workspaceId,
                  data,
                  (v) => token = v,
                );
                if (!d.mounted) return;
                if (scope != c.currentScope) {
                  Navigator.pop(d, false);
                  return;
                }
                if (token != null) await showInvitationTokenDialog(d, token!);
                if (!c.isClosed && scope == c.currentScope) {
                  await c.load(refresh: true);
                }
                if (d.mounted) Navigator.pop(d, true);
              } catch (e) {
                if (d.mounted) {
                  set(() {
                    saving = false;
                    error = ApiErrorParser.parse(e).message;
                  });
                }
              }
            }

            return PopScope(
              canPop: !saving,
              child: AlertDialog(
                title: Text(d.tr(invitationSteps[step])),
                content: inviteSteps(d, step, data, form, error),
                actions: [
                  TextButton(
                    onPressed: saving ? null : () => Navigator.pop(d, false),
                    child: Text(d.tr('Cancel')),
                  ),
                  if (step > 0)
                    TextButton(
                      onPressed: saving ? null : () => set(() => step--),
                      child: Text(d.tr('Back')),
                    ),
                  FilledButton(
                    onPressed: saving ? null : next,
                    child: Text(d.tr(step == 3 ? 'Invite Employee' : 'Next')),
                  ),
                ],
              ),
            );
          },
        ),
      ) ??
      false;
}

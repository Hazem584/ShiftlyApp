import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import '../../domain/budget_info.dart';
import '../cubit/salary_expenses_cubit.dart';
import 'budget_goal_form_fields.dart';

Future<void> editGoal(
  BuildContext context,
  SalaryExpensesCubit c,
  Json? g,
) async {
  final form = GlobalKey<FormState>();
  final data = <String, dynamic>{};
  var busy = false;
  String? error;
  await showDialog<void>(
    useRootNavigator: false,
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, set) {
        final theme = Theme.of(ctx);
        return AlertDialog(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              Text(ctx.tr('Savings goal')),
              Text(
                ctx.tr(
                  'Set a target to save for (e.g. phone, travel, emergency fund).',
                ),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          content: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 320, maxWidth: 420),
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(top: 6),
              child: Form(
                key: form,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 14,
                  children: [
                    for (final f in goalFieldSpecs)
                      buildGoalFormField(
                        ctx,
                        f,
                        g,
                        c.state.currency,
                        busy,
                        data,
                      ),
                    if (error != null)
                      Text(
                        error!,
                        style: TextStyle(color: theme.colorScheme.error),
                      ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(ctx.tr('Cancel')),
            ),
            FilledButton(
              onPressed: busy
                  ? null
                  : () async {
                      if (!form.currentState!.validate()) return;
                      set(() => busy = true);
                      final ok = await c.goal(data, g?['id']);
                      if (ctx.mounted) {
                        if (ok) {
                          Navigator.pop(ctx);
                        } else {
                          set(() {
                            busy = false;
                            error = c.state.error;
                          });
                        }
                      }
                    },
              child: Text(ctx.tr('Save')),
            ),
          ],
        );
      },
    ),
  );
}

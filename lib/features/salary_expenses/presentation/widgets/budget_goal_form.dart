import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import '../../domain/budget_info.dart';
import '../../domain/budget_math.dart';
import '../cubit/salary_expenses_cubit.dart';

Future<void> editGoal(
  BuildContext context,
  SalaryExpensesCubit c,
  Json? g,
) async {
  const decimal = TextInputType.numberWithOptions(decimal: true);
  final form = GlobalKey<FormState>();
  final fields = {
    'title': 'Goal name',
    'target': 'Target',
    'initial': 'Starting balance',
    'monthly': 'Monthly saving',
  };
  final data = <String, dynamic>{};
  var busy = false;
  String? error;
  await showDialog<void>(
    useRootNavigator: false,
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, set) => AlertDialog(
        title: Text(ctx.tr('Savings goal')),
        content: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 300),
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(top: 6),
            child: Form(
              key: form,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 14,
                children: [
                  for (final f in fields.entries)
                    TextFormField(
                      initialValue:
                          g?[f.key]?.toString() ??
                          (f.key == 'initial' ? '0' : ''),
                      enabled: !busy,
                      keyboardType: f.key == 'title'
                          ? TextInputType.text
                          : decimal,
                      decoration: InputDecoration(labelText: ctx.tr(f.value)),
                      validator: (v) {
                        final t = v!.trim();
                        data[f.key] = f.key == 'title'
                            ? t
                            : parseMoney(t, zero: f.key == 'initial');
                        return t.isEmpty ||
                                t.length > 120 ||
                                data[f.key] == null
                            ? ctx.tr('Invalid value')
                            : null;
                      },
                    ),
                  if (error != null)
                    Text(
                      error!,
                      style: TextStyle(color: Theme.of(ctx).colorScheme.error),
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
                    if (!ctx.mounted) return;
                    if (ok) return Navigator.pop(ctx);
                    set(() {
                      busy = false;
                      error = c.state.error;
                    });
                  },
            child: Text(ctx.tr('Save')),
          ),
        ],
      ),
    ),
  );
}

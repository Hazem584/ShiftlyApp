import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import '../budget_alerts.dart';
import '../budget_permission.dart';
import '../budget_preferences.dart';
import '../cubit/salary_expenses_cubit.dart';

Future<void> budgetSettings(
  BuildContext context,
  BudgetPreferences p,
  SalaryExpensesCubit c,
) async {
  final prefs = p.prefs;
  if (prefs == null) return;
  String? error;
  await showModalBottomSheet<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, set) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (c.schedule?.rule == null)
                ListTile(
                  title: Text(ctx.tr('Payday')),
                  trailing: DropdownButton<int>(
                    value: p.payday,
                    items: [
                      for (int i = 1; i <= 31; i++)
                        DropdownMenuItem(value: i, child: Text('$i')),
                    ],
                    onChanged: (v) async {
                      await prefs.setInt('${p.key}.day', v!);
                      if (ctx.mounted) set(() {});
                    },
                  ),
                ),
              if (p.mobile) ...[
                SwitchListTile(
                  value: p.locked,
                  title: Text(ctx.tr('Require device unlock')),
                  onChanged: (v) async {
                    if (await p.verify(ctx.tr('Unlock my budget'))) {
                      await prefs.setBool('${p.key}.lock', v);
                    } else {
                      error = 'Verification failed';
                    }
                    if (ctx.mounted) set(() {});
                  },
                ),
                SwitchListTile(
                  value: p.notify,
                  title: Text(ctx.tr('Budget reminders')),
                  subtitle: Text(
                    ctx.tr('No names or amounts on the lock screen'),
                  ),
                  onChanged: (v) async {
                    if (v && !await requestBudgetAlerts()) {
                      if (ctx.mounted) {
                        set(
                          () =>
                              error = 'Enable notifications in device settings',
                        );
                      }
                      return;
                    }
                    await prefs.setBool('${p.key}.notify', v);
                    if (ctx.mounted) {
                      set(() => error = null);
                      await syncBudgetAlerts(
                        p,
                        c.state,
                        AppLocalizations.of(ctx),
                      );
                    }
                  },
                ),
              ],
              if (error != null) Text(ctx.tr(error!)),
            ],
          ),
        ),
      ),
    ),
  );
  if (c.schedule?.rule == null &&
      !c.isClosed &&
      c.payday != null &&
      c.payday != p.payday) {
    await c.configure(p.payday);
  }
}

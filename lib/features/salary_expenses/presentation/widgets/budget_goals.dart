import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import '../../domain/budget_info.dart';
import '../../domain/budget_math.dart';
import '../cubit/salary_expenses_cubit.dart';
import 'budget_confirm.dart';
import 'budget_goal_form.dart';

Widget budgetGoals(BuildContext context, SalaryExpensesCubit c) {
  final s = c.state;
  return ExpansionTile(
    title: Text(context.tr('Savings goals')),
    leading: const Icon(Icons.savings_outlined),
    children: [
      for (final g in s.info.goals) goalTile(context, c, g),
      TextButton.icon(
        onPressed: s.busy ? null : () => editGoal(context, c, null),
        icon: const Icon(Icons.add),
        label: Text(context.tr('Add goal')),
      ),
      Text(context.tr('Paid savings linked to a goal update its progress.')),
    ],
  );
}

Widget goalTile(BuildContext context, SalaryExpensesCubit c, Json g) {
  final s = c.state;
  final target = cents(g['target']), saved = cents(g['saved']), monthly = cents(g['monthly']);
  final left = (target - saved).clamp(0, target);
  return ListTile(
    title: Text(g['title']),
    subtitle: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('${s.money(saved / 100)} / ${s.money(target / 100)}'),
        LinearProgressIndicator(value: (saved / target).clamp(0.0, 1.0)),
        Text(
          '${context.tr("Remaining")} ${s.money(left / 100)} • ${s.money(monthly / 100)} / ${context.tr("Month")}',
        ),
        Text(
          left == 0
              ? context.tr('Goal reached')
              : '${(left / monthly).ceil()} ${context.tr("months left")}',
        ),
      ],
    ),
    onTap: s.busy ? null : () => editGoal(context, c, g),
    trailing: IconButton(
      icon: const Icon(Icons.delete_outline),
      onPressed: s.busy
          ? null
          : () async {
              if (await confirmBudget(context, 'Delete goal and keep savings entries?')) {
                await c.goal(null, g['id']);
              }
            },
    ),
  );
}

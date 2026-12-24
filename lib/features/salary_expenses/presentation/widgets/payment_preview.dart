import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import '../../domain/budget_math.dart';
import '../../domain/pay_cycle.dart';
import '../../domain/salary_expense.dart';
import '../../domain/salary_expense_category.dart';
import '../cubit/salary_expenses_cubit.dart';
import 'budget_draft.dart';

Widget preview(
  BuildContext context,
  BudgetDraft d,
  Map<String, Future<SalaryExpensesState>> cache,
  VoidCallback update,
) {
  final value = parseMoney(d.amount);
  if (value == null || d.c.payday == null || d.c.state.hidden) {
    return const SizedBox.shrink();
  }
  final key = monthKey(d.target);
  Widget render(SalaryExpensesState s) {
    final expense = SalaryExpense(
      id: 'draft',
      workspaceId: d.c.workspaceId,
      year: d.date.year,
      month: d.date.month,
      title: d.title,
      amount: value,
      category: d.category,
      goalId: d.category == SalaryExpenseCategory.savings ? d.goal : null,
    );
    final revised = s.copyWith(
      items: [
        for (final e in s.items)
          if (e.id != d.initial?.id) e,
        expense,
      ],
    );
    final after = cents(revised.remaining);
    return Text(
      '${context.tr("First payment impact")} • ${isoDay(d.target)}\n${context.tr("Before payment")} ${s.money(s.remaining)}\n${context.tr("After payment")} ${s.money(after / 100)}',
      style: Theme.of(context).textTheme.titleSmall,
    );
  }

  if (d.target == d.c.state.cycle!.start) return render(d.c.state);
  return FutureBuilder(
    key: ValueKey(key),
    future: cache.putIfAbsent(key, () => d.c.snapshot(d.target)),
    builder: (ctx, snap) {
      if (snap.hasError) {
        return TextButton(
          onPressed: () {
            cache.remove(key);
            update();
          },
          child: Text(ctx.tr('Retry')),
        );
      }
      return snap.hasData
          ? render(snap.data!)
          : const LinearProgressIndicator();
    },
  );
}

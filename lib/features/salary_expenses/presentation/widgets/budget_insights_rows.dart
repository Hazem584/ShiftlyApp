import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/widgets/animated_number_text.dart';
import 'package:shiftly/core/widgets/motion_helpers.dart';

import '../../domain/budget_math.dart';
import '../../domain/salary_expense_category.dart';
import '../cubit/salary_expenses_cubit.dart';
import 'budget_insight_line.dart';

export 'budget_insight_line.dart';

Widget budgetSpendingExpansion(
  BuildContext context,
  SalaryExpensesState s,
  int elapsedDays,
) {
  final paid = s.items.where((e) => e.isPaid);
  final saved = s.sum(
    paid.where((e) => e.category == SalaryExpenseCategory.savings),
  );
  final groups = <String, int>{};
  for (final e in paid.where(
    (e) => e.category != SalaryExpenseCategory.savings,
  )) {
    final key = e.customCategory ?? context.tr(e.category.label);
    groups[key] = (groups[key] ?? 0) + cents(e.amount);
  }
  final sorted = groups.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  final spent = cents(s.paidExpenses) - cents(saved);
  final diff = spent - cents(s.info.previous);
  return ExpansionTile(
    tilePadding: EdgeInsets.zero,
    shape: const Border(),
    collapsedShape: const Border(),
    childrenPadding: const EdgeInsets.only(top: 6),
    title: Text(context.tr('Spending insights')),
    children: [
      ListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(context.tr('Paid spending')),
        subtitle: AnimatedNumberText(
          value: spent / 100,
          format: (v) => s.money(v),
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
      budgetInsightLine(
        context,
        'Daily average',
        s.money(spent / 100 / elapsedDays),
      ),
      budgetInsightLine(
        context,
        'Change vs previous month',
        '${diff > 0 ? "+" : ""}${s.money(diff / 100)}',
      ),
      budgetInsightLine(
        context,
        'Savings',
        '${s.money(saved)} • ${s.income > 0 ? (saved * 100 / s.income).toStringAsFixed(1) : "—"}%',
      ),
      if (spent > 0)
        for (final row in sorted) ...[
          budgetInsightLine(
            context,
            row.key,
            '${s.money(row.value / 100)} • ${(row.value * 100 / spent).round()}%',
            localized: true,
          ),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: row.value / spent),
            duration: motionDuration(context, 450),
            builder: (_, v, _) => LinearProgressIndicator(
              value: v,
              minHeight: 7,
              borderRadius: BorderRadius.circular(5),
            ),
          ),
        ],
    ],
  );
}

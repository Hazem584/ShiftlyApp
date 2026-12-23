import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import '../../domain/budget_math.dart';
import '../../domain/salary_expense_category.dart';
import '../cubit/salary_expenses_cubit.dart';

Widget budgetInsightLine(
  BuildContext context,
  String label,
  String value, {
  bool localized = false,
}) => Padding(
  padding: const EdgeInsets.symmetric(vertical: 4),
  child: Row(
    children: [
      Expanded(child: Text(localized ? label : context.tr(label))),
      const SizedBox(width: 12),
      Flexible(
        child: Text(
          value,
          textAlign: TextAlign.end,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
    ],
  ),
);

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
      budgetInsightLine(context, 'Paid spending', s.money(spent / 100)),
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
      for (final row in sorted) ...[
        budgetInsightLine(
          context,
          row.key,
          '${s.money(row.value / 100)} • ${(row.value * 100 / spent).round()}%',
          localized: true,
        ),
        LinearProgressIndicator(
          value: row.value / spent,
          minHeight: 7,
          borderRadius: BorderRadius.circular(5),
        ),
      ],
    ],
  );
}

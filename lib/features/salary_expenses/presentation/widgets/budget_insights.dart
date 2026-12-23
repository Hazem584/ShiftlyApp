import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import '../../domain/budget_math.dart';
import '../../domain/salary_expense_category.dart';
import '../cubit/salary_expenses_cubit.dart';

Widget budgetInsights(BuildContext context, SalaryExpensesState s, int day, DateTime now) {
  final current = now.year == s.year && now.month == s.month;
  final days = daysLeft(now, day);
  final paid = s.items.where((e) => e.isPaid);
  final saved = s.sum(paid.where((e) => e.category == SalaryExpenseCategory.savings));
  final groups = <String, int>{};
  for (final e in paid.where((e) => e.category != SalaryExpenseCategory.savings)) {
    final key = e.customCategory ?? context.tr(e.category.label);
    groups[key] = (groups[key] ?? 0) + cents(e.amount);
  }
  final sorted = groups.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
  final spent = cents(s.paidExpenses) - cents(saved);
  final diff = spent - cents(s.info.previous);
  Widget line(String label, String value, {bool localized = false}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        Expanded(child: Text(localized ? label : context.tr(label))),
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
  return Card(
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.tr(s.closed ? 'Closed payroll' : 'Estimated payroll')),
          line('Paid', s.money(s.paidExpenses)),
          line('Planned', s.money(s.plannedExpenses)),
          line(
            'Before unpaid commitments',
            s.money((cents(s.netPayable) - cents(s.paidExpenses)) / 100),
          ),
          if (current) ...[
            line('Daily allowance', s.money(cents(s.remaining).clamp(0, 1 << 52) ~/ days / 100)),
            Text('$days ${context.tr("days until payday")} • ${isoDay(budgetPayday(now, day))}'),
          ],
          if (!s.hidden)
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: Text(context.tr('Spending insights')),
              children: [
                line('Paid spending', s.money(spent / 100)),
                line(
                  'Daily average',
                  s.money(spent / 100 / (current ? now.day : DateTime(s.year, s.month + 1, 0).day)),
                ),
                line('Change vs previous month', '${diff > 0 ? "+" : ""}${s.money(diff / 100)}'),
                line(
                  'Savings',
                  '${s.money(saved)} • ${s.netPayable > 0 ? (saved * 100 / s.netPayable).toStringAsFixed(1) : "—"}%',
                ),
                for (final row in sorted) ...[
                  line(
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
            ),
        ],
      ),
    ),
  );
}

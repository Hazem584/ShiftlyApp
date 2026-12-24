import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import '../../domain/budget_math.dart';
import '../../domain/pay_cycle.dart';
import '../cubit/salary_expenses_cubit.dart';
import 'budget_insights_rows.dart';
import 'receipt_dialog.dart';

Widget budgetInsights(
  BuildContext context,
  SalaryExpensesCubit c,
  DateTime now,
) {
  final s = c.state, p = s.cycle;
  final today = civil(now);
  final daily = p?.allowance(s.remaining, today);
  final elapsed = p == null ? now.day : today.difference(p.start).inDays + 1;
  final confirmed = p?.received != null;
  final upcoming = p != null && p.start.isAfter(today);
  Widget line(String key, double amount) =>
      budgetInsightLine(context, key, s.money(amount));
  return Card(
    margin: EdgeInsets.zero,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [
          if (p != null) ...[
            Text(
              '${context.tr(confirmed ? "Salary received" : "Awaiting receipt")} • ${isoDay(p.start)}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (p.span == null)
              Text('${context.tr("Salary month")} ${monthKey(p.earned)}'),
            if (!confirmed && upcoming)
              Text(
                '${p.start.difference(today).inDays} ${context.tr("days until payday")}',
              ),
            if (p.contains(today))
              Text('${context.tr("Next payday")} • ${isoDay(p.next)}'),
          ],
          line(confirmed ? 'Received amount' : 'Estimated salary', s.income),
          if (p != null) line('Opening balance', p.opening),
          line('Expenses paid', s.paidExpenses),
          if (p != null && !upcoming) line('Recorded cash balance', s.cash),
          line('Still to pay', s.plannedExpenses),
          if (s.reserve > 0) line('Reserved for savings', s.reserve),
          if (s.isOverBudget)
            Text(
              context.tr('Commitments exceed your budget'),
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          if (daily != null)
            line('Daily spending limit', daily)
          else if (!confirmed)
            Text(
              context.tr('Daily spending appears after you confirm receipt.'),
            ),
          if (p != null && !s.hidden)
            OutlinedButton.icon(
              onPressed: s.busy ? null : () => receiptDialog(context, c),
              icon: const Icon(Icons.account_balance_wallet_outlined),
              label: Text(
                context.tr(
                  confirmed
                      ? 'Edit receipt and balance'
                      : 'Confirm receipt or set balance',
                ),
              ),
            ),
          if (!s.hidden && !upcoming)
            budgetSpendingExpansion(context, s, elapsed.clamp(1, 31)),
        ],
      ),
    ),
  );
}

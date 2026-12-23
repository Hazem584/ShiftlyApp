import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import '../../domain/budget_math.dart';
import '../cubit/salary_expenses_cubit.dart';
import 'budget_insights_rows.dart';

Widget budgetInsights(
  BuildContext context,
  SalaryExpensesState s,
  int day,
  DateTime now,
) {
  final theme = Theme.of(context);
  final colors = theme.colorScheme;
  final current = now.year == s.year && now.month == s.month;
  final days = daysLeft(now, day);
  final elapsedDays = current ? now.day : DateTime(s.year, s.month + 1, 0).day;
  return Card(
    margin: EdgeInsets.zero,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [
          Text(
            context.tr(s.closed ? 'Closed payroll' : 'Estimated payroll'),
            style: theme.textTheme.labelMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          budgetInsightLine(context, 'Paid', s.money(s.paidExpenses)),
          budgetInsightLine(context, 'Planned', s.money(s.plannedExpenses)),
          budgetInsightLine(
            context,
            'Before unpaid commitments',
            s.money((cents(s.netPayable) - cents(s.paidExpenses)) / 100),
          ),
          if (current) ...[
            budgetInsightLine(
              context,
              'Daily allowance',
              s.money(cents(s.remaining).clamp(0, 1 << 52) ~/ days / 100),
            ),
            Text(
              '$days ${context.tr("days until payday")} • ${isoDay(budgetPayday(now, day))}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
          if (!s.hidden) budgetSpendingExpansion(context, s, elapsedDays),
        ],
      ),
    ),
  );
}

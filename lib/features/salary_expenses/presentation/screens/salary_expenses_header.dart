import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/widgets/app_content_loading.dart';

import '../budget_preferences.dart';
import '../cubit/salary_expenses_cubit.dart';
import '../widgets/budget_filter_sheet.dart';
import '../widgets/budget_goals.dart';
import '../widgets/budget_insights.dart';
import '../widgets/salary_budget_summary_card.dart';
import '../widgets/salary_expense_category_chips.dart';

Widget buildSalaryExpensesHeader(
  BuildContext context,
  SalaryExpensesCubit c,
  SalaryExpensesState s,
  BudgetPreferences? p,
) {
  final now = p?.now ?? DateTime.now();
  final delta = (now.year - s.year) * 12 + now.month - s.month;
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 14,
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            tooltip: context.tr('Previous month'),
            onPressed: s.busy || s.year == 2020 && s.month == 1
                ? null
                : () => c.changeMonth(-1),
            icon: const Icon(Icons.chevron_left),
          ),
          Text(
            MaterialLocalizations.of(context)
                .formatMonthYear(DateTime(s.year, s.month)),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          IconButton(
            tooltip: context.tr('Next month'),
            onPressed: s.busy || s.year == 2100 && s.month == 12
                ? null
                : () => c.changeMonth(1),
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
      if (delta != 0)
        Center(
          child: TextButton(
            onPressed: s.busy ? null : () => c.changeMonth(delta),
            child: Text(context.tr('Current month')),
          ),
        ),
      if (s.loading) const AppContentLoading(rows: 3),
      if (s.error != null) ...[
        Text(
          context.tr(s.error!),
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
        TextButton(onPressed: c.load, child: Text(context.tr('Retry'))),
      ],
      if (s.ready) ...[
        SalaryBudgetSummaryCard(state: s),
        budgetInsights(context, s, p?.payday ?? 1, now),
        if (!s.hidden) budgetGoals(context, c),
        if (s.notice != null) Text(context.tr(s.notice!)),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            onPressed: s.busy ? null : () => budgetFilters(context, c),
            icon: const Icon(Icons.tune),
            label: Text(context.tr('Search, filter and sort')),
          ),
        ),
        SalaryExpenseCategoryChips(
          selected: s.categoryFilter,
          onSelected: c.setCategoryFilter,
        ),
        if (s.visibleItems.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Center(
              child: Text(
                context.tr(
                  s.items.isEmpty
                      ? 'No expenses recorded for this month yet.'
                      : 'No matching expenses',
                ),
              ),
            ),
          ),
      ],
    ],
  );
}

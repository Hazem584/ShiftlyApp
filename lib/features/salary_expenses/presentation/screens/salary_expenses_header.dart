import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/widgets/app_content_loading.dart';

import '../budget_preferences.dart';
import '../cubit/salary_expenses_cubit.dart';
import '../widgets/budget_filter_sheet.dart';
import '../widgets/budget_goals.dart';
import '../widgets/budget_insights.dart';
import '../widgets/budget_settings.dart';
import '../widgets/salary_budget_summary_card.dart';
import '../widgets/salary_expense_category_chips.dart';
import 'cycle_navigation.dart';

Widget buildSalaryExpensesHeader(
  BuildContext context,
  SalaryExpensesCubit c,
  SalaryExpensesState s,
  BudgetPreferences? p,
) {
  final now = p?.now ?? c.today;

  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 14,
    children: [
      if (c.payday != null) cycleNavigation(context, c),
      if (s.loading) const AppContentLoading(rows: 3),
      if (s.error != null) ...[
        Text(
          context.tr(s.error!),
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
        TextButton(onPressed: c.load, child: Text(context.tr('Retry'))),
      ],
      if (c.schedule?.rule == null &&
          s.ready &&
          p != null &&
          s.cycle != null &&
          p.prefs?.containsKey('${p.key}.day') == false)
        OutlinedButton.icon(
          icon: const Icon(Icons.event),
          onPressed: s.busy ? null : () => budgetSettings(context, p, c),
          label: Text(context.tr('Choose your monthly payday')),
        ),
      if (s.ready) ...[
        SalaryBudgetSummaryCard(state: s),
        budgetInsights(context, c, now),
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
                      ? 'No expenses for this cycle yet.'
                      : 'No matching expenses',
                ),
              ),
            ),
          ),
      ],
    ],
  );
}

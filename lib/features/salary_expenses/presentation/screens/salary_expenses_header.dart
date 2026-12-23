import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/widgets/app_content_loading.dart';

import '../cubit/salary_expenses_cubit.dart';
import '../widgets/salary_budget_summary_card.dart';
import '../widgets/salary_expense_category_chips.dart';

Widget buildSalaryExpensesHeader(
  BuildContext context,
  SalaryExpensesCubit cubit,
  SalaryExpensesState state,
) {
  final colors = Theme.of(context).colorScheme;
  final items = state.visibleItems;
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            tooltip: context.tr('Previous month'),
            onPressed: state.busy ? null : () => cubit.changeMonth(-1),
            icon: const Icon(Icons.chevron_left_rounded),
          ),
          Text(
            '${state.year}-${state.month.toString().padLeft(2, '0')}',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          IconButton(
            tooltip: context.tr('Next month'),
            onPressed: state.busy ? null : () => cubit.changeMonth(1),
            icon: const Icon(Icons.chevron_right_rounded),
          ),
        ],
      ),
      const SizedBox(height: 8),
      SalaryBudgetSummaryCard(state: state),
      const SizedBox(height: 12),
      SalaryExpenseCategoryChips(
        selected: state.categoryFilter,
        onSelected: cubit.setCategoryFilter,
      ),
      if (state.notice != null)
        Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Text(
            context.tr(state.notice!),
            style: TextStyle(color: colors.primary),
          ),
        ),
      if (state.error != null)
        Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Text(
            context.tr(state.error!),
            style: TextStyle(color: colors.error),
          ),
        ),
      if (state.loading && state.items.isEmpty)
        const Padding(
          padding: EdgeInsets.only(top: 16),
          child: AppContentLoading(rows: 3),
        ),
      if (!state.loading && items.isEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 28),
          child: Center(
            child: Text(context.tr('No expenses recorded for this month yet.')),
          ),
        ),
    ],
  );
}

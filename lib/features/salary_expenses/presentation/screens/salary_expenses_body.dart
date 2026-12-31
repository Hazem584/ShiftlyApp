import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/widgets/dashboard_refresh.dart';

import '../budget_preferences.dart';
import '../cubit/salary_expenses_cubit.dart';
import '../widgets/budget_confirm.dart';
import '../widgets/salary_expense_form_sheet.dart';
import '../widgets/salary_expense_tile.dart';
import 'salary_expenses_header.dart';
import 'timeline.dart';

Widget buildSalaryExpensesBody(
  BuildContext context,
  SalaryExpensesCubit c,
  SalaryExpensesState s,
  BudgetPreferences? p,
) {
  if (s.timeline) return Timeline(c);
  final rows = s.visibleItems;
  return DashboardRefresh(
    onRefresh: c.load,
    child: CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.all(14),
          sliver: SliverToBoxAdapter(
            child: buildSalaryExpensesHeader(context, c, s, p),
          ),
        ),
        if (s.ready)
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            sliver: SliverList.builder(
              itemCount: rows.length,
              itemBuilder: (context, i) {
                final e = rows[i];
                final plan = s.info.plan(e.seriesId, s.currency);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: SalaryExpenseTile(
                    expense: e,
                    currency: s.currency,
                    hidden: s.hidden,
                    plan: plan.isEmpty
                        ? ''
                        : '${context.tr("Paid / total • remaining • end")}\n$plan',
                    busy: s.busy,
                    onTogglePaid: () => c.togglePaid(e),
                    onEdit: () =>
                        showSalaryExpenseFormSheet(context, c, initial: e),
                    onDelete: () async {
                      if (await confirmBudget(context, 'Delete expense?')) {
                        await c.remove(e.id);
                      }
                    },
                    onStop: () async {
                      if (await confirmBudget(
                        context,
                        'Remove future unpaid payments?',
                      )) {
                        await c.stop(e.id);
                      }
                    },
                  ),
                );
              },
            ),
          ),
      ],
    ),
  );
}

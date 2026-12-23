import 'package:flutter/material.dart';

import '../cubit/salary_expenses_cubit.dart';
import '../widgets/salary_expense_form_sheet.dart';
import '../widgets/salary_expense_tile.dart';
import 'salary_expenses_header.dart';

Widget buildSalaryExpensesBody(
  BuildContext context,
  SalaryExpensesCubit cubit,
  SalaryExpensesState state,
) {
  final items = state.visibleItems;
  return RefreshIndicator(
    onRefresh: cubit.load,
    child: CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          sliver: SliverToBoxAdapter(
            child: buildSalaryExpensesHeader(context, cubit, state),
          ),
        ),
        if (items.isNotEmpty)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
            sliver: SliverList.builder(
              itemCount: items.length,
              itemBuilder: (context, index) {
                final exp = items[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: SalaryExpenseTile(
                    expense: exp,
                    currency: state.currency,
                    busy: state.busy,
                    onTogglePaid: () => cubit.togglePaid(exp),
                    onDelete: () => cubit.remove(exp.id),
                    onEdit: () async {
                      final r = await showSalaryExpenseFormSheet(
                        context,
                        initial: exp,
                      );
                      if (r != null) {
                        await cubit.edit(
                          exp.id,
                          title: r.title,
                          amount: r.amount,
                          category: r.category,
                          note: r.note,
                          isPaid: r.isPaid,
                        );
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

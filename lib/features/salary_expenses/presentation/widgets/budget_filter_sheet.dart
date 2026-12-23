import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import '../cubit/budget_filter.dart';
import '../cubit/salary_expenses_cubit.dart';

Future<void> budgetFilters(BuildContext context, SalaryExpensesCubit c) async {
  final f = c.state.filter;
  var text = f.text, order = f.order;
  var paid = f.paid, label = f.label;
  final result = await showModalBottomSheet<BudgetFilter>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => StatefulBuilder(
      builder: (context, set) => SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(20, 16, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                initialValue: text,
                onChanged: (v) => text = v,
                decoration: InputDecoration(
                  labelText: context.tr('Search expenses'),
                  prefixIcon: const Icon(Icons.search),
                ),
              ),
              Wrap(
                spacing: 6,
                children: [
                  for (final p in <bool?>[null, true, false])
                    ChoiceChip(
                      label: Text(
                        context.tr(
                          p == null
                              ? 'All'
                              : p
                              ? 'Paid'
                              : 'Planned',
                        ),
                      ),
                      selected: paid == p,
                      onSelected: (_) => set(() => paid = p),
                    ),
                ],
              ),
              Wrap(
                spacing: 6,
                children: [
                  for (final o in ['Newest', 'Oldest', 'Highest', 'Lowest'])
                    ChoiceChip(
                      label: Text(context.tr(o)),
                      selected: order == o,
                      onSelected: (_) => set(() => order = o),
                    ),
                ],
              ),
              Wrap(
                spacing: 6,
                children: [
                  for (final v in c.state.info.labels)
                    FilterChip(
                      label: Text(v),
                      selected: label == v,
                      onSelected: (on) => set(() => label = on ? v : null),
                    ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, const BudgetFilter()),
                    child: Text(context.tr('Reset')),
                  ),
                  FilledButton(
                    onPressed: () => Navigator.pop(
                      ctx,
                      BudgetFilter(
                        category: f.category,
                        text: text,
                        order: order,
                        paid: paid,
                        label: label,
                      ),
                    ),
                    child: Text(context.tr('Apply')),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
  if (result != null && !c.isClosed) c.filter(result);
}

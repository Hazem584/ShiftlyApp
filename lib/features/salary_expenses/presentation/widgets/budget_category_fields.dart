import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import '../../domain/salary_expense_category.dart';
import 'budget_draft.dart';
import 'salary_expense_category_wrap.dart';

Widget budgetCategories(
  BuildContext context,
  BudgetDraft d,
  VoidCallback update,
) {
  final info = d.c.state.info;
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: [
      buildSalaryExpenseCategoryWrap(
        context,
        selected: d.category,
        onSelected: (v) {
          d.category = v;
          update();
        },
      ),
      if (d.category == SalaryExpenseCategory.other) ...[
        TextFormField(
          key: ValueKey(info.labels.contains(d.custom) ? d.custom : 'custom'),
          initialValue: d.custom,
          maxLength: 40,
          decoration: InputDecoration(labelText: context.tr('Custom category')),
          onChanged: (v) => d.custom = v,
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final label in info.labels)
              ActionChip(
                label: Text(label),
                onPressed: () {
                  d.custom = label;
                  update();
                },
              ),
          ],
        ),
      ],
      if (d.category == SalaryExpenseCategory.savings && info.goals.isNotEmpty)
        DropdownButtonFormField<String>(
          initialValue: d.goal ?? '',
          isExpanded: true,
          decoration: InputDecoration(labelText: context.tr('Savings goal')),
          items: [
            DropdownMenuItem(value: '', child: Text(context.tr('None'))),
            for (final g in info.goals)
              DropdownMenuItem(
                value: g['id'] as String,
                child: Text(g['title'] as String),
              ),
          ],
          onChanged: (v) => d.goal = v == '' ? null : v,
        ),
    ],
  );
}

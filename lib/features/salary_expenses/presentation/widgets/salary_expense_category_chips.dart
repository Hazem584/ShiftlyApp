import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import '../../domain/salary_expense_category.dart';
import 'salary_expense_category_icon.dart';

class SalaryExpenseCategoryChips extends StatelessWidget {
  const SalaryExpenseCategoryChips({
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final SalaryExpenseCategory? selected;
  final ValueChanged<SalaryExpenseCategory?> onSelected;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children: [
        Padding(
          padding: const EdgeInsets.only(right: 8),
          child: ChoiceChip(
            label: Text(context.tr('All categories')),
            selected: selected == null,
            onSelected: (_) => onSelected(null),
          ),
        ),
        for (final category in SalaryExpenseCategory.values)
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              avatar: Icon(salaryExpenseCategoryIcon(category), size: 16),
              label: Text(context.tr(category.label)),
              selected: selected == category,
              onSelected: (_) => onSelected(category),
            ),
          ),
      ],
    ),
  );
}

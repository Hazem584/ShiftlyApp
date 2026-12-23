import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import '../../domain/salary_expense_category.dart';
import 'salary_expense_category_icon.dart';

Widget buildSalaryExpenseCategoryWrap(
  BuildContext context, {
  required SalaryExpenseCategory selected,
  required ValueChanged<SalaryExpenseCategory> onSelected,
}) => Wrap(
  spacing: 8,
  runSpacing: 8,
  children: [
    for (final c in SalaryExpenseCategory.values)
      ChoiceChip(
        avatar: Icon(salaryExpenseCategoryIcon(c), size: 16),
        label: Text(context.tr(c.label)),
        selected: selected == c,
        onSelected: (_) => onSelected(c),
      ),
  ],
);

import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import '../cubit/salary_expenses_cubit.dart';
import 'budget_category_fields.dart';
import 'budget_dates.dart';
import 'budget_draft.dart';
import 'budget_repeat_section.dart';
import 'payment_preview.dart';
import 'salary_expense_form_fields.dart';
import 'salary_expense_form_layout.dart';

List<Widget> expenseFields(
  BuildContext context,
  BudgetDraft d,
  VoidCallback update,
  Map<String, Future<SalaryExpensesState>> cache,
) => [
  buildExpenseSheetHeader(context, isEdit: d.initial != null),
  buildSalaryExpenseFormTextFields(context, d, update),
  buildExpensePaidSwitch(
    context,
    paid: d.paid,
    onChanged: (v) {
      d.paid = v;
      update();
    },
  ),
  budgetDates(context, d, update),
  preview(context, d, cache, update),
  budgetCategories(context, d, update),
  buildBudgetRepeatSection(context, d, update),
  TextFormField(
    initialValue: d.note,
    maxLength: 500,
    onChanged: (v) => d.note = v,
    decoration: InputDecoration(
      labelText: context.tr('Note (optional)'),
      hintText: context.tr('Any extra details...'),
      counterText: '',
    ),
  ),
];

import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import 'budget_draft.dart';

Widget buildSalaryExpenseFormTextFields(BuildContext context, BudgetDraft d) =>
    Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        TextFormField(
          key: const Key('salary-expense-title-input'),
          initialValue: d.title,
          onChanged: (v) => d.title = v,
          maxLength: 120,
          decoration: InputDecoration(
            labelText: context.tr('Expense title'),
            counterText: '',
          ),
        ),
        TextFormField(
          key: const Key('salary-expense-amount-input'),
          initialValue: d.amount,
          onChanged: (v) => d.amount = v,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: context.tr('Amount'),
            suffixText: d.c.state.currency,
          ),
        ),
      ],
    );

import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

Widget buildSalaryExpenseFormTextFields(
  BuildContext context, {
  required TextEditingController title,
  required TextEditingController amount,
}) => Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: [
    TextField(
      key: const Key('salary-expense-title-input'),
      controller: title,
      decoration: InputDecoration(labelText: context.tr('Expense title')),
    ),
    const SizedBox(height: 12),
    TextField(
      key: const Key('salary-expense-amount-input'),
      controller: amount,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(labelText: context.tr('Amount')),
    ),
  ],
);

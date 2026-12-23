import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import 'budget_draft.dart';

Widget budgetFrequencyPicker(
  BuildContext context,
  BudgetDraft d,
  VoidCallback update,
) => Wrap(
  spacing: 8,
  runSpacing: 8,
  children: [
    for (final f in ['weekly', 'monthly', 'installment'])
      ChoiceChip(
        label: Text(context.tr(f)),
        selected: d.frequency == f,
        onSelected: (on) {
          d.frequency = on ? f : null;
          d.end = null;
          update();
        },
      ),
  ],
);

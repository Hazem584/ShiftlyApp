import 'package:flutter/material.dart';

import 'budget_date_tile.dart';
import 'budget_draft.dart';
import 'budget_repeat_section.dart';

Widget budgetDates(BuildContext context, BudgetDraft d, VoidCallback update) {
  final y = d.date.year, m = d.date.month;
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 10,
    children: [
      budgetDateTile(
        context,
        label: 'Expense date',
        subtitle: 'Day this expense belongs to',
        value: d.date,
        initialDate: d.date,
        firstDate: DateTime(y, m),
        lastDate: DateTime(y, m + 1, 0),
        allowClear: false,
        onChanged: (v) {
          if (v != null) {
            d.date = v;
            d.end = null;
            update();
          }
        },
      ),
      budgetDateTile(
        context,
        label: 'Due date (optional)',
        subtitle: 'Payment deadline',
        value: d.due,
        initialDate: d.due ?? d.date,
        firstDate: DateTime(2020),
        lastDate: DateTime(2100, 12, 31),
        allowClear: true,
        onChanged: (v) {
          d.due = v;
          update();
        },
      ),
      buildBudgetRepeatSection(context, d, update),
    ],
  );
}

import 'package:flutter/material.dart';

import 'budget_date_tile.dart';
import 'budget_draft.dart';
import 'funding_picker.dart';

Widget budgetDates(BuildContext context, BudgetDraft d, VoidCallback update) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 10,
    children: [
      budgetDateTile(
        context,
        label: d.paid ? 'Actual payment date' : 'Expected payment date',
        subtitle: 'Choose any month',
        value: d.date,
        initialDate: d.date,
        firstDate: DateTime(2020),
        lastDate: DateTime(2100, 12, 31),
        allowClear: false,
        onChanged: (v) {
          if (v != null) {
            d.date = v;
            d.end = null;
            update();
          }
        },
      ),
      if (d.c.payday != null) fundingPicker(context, d, update),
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
    ],
  );
}

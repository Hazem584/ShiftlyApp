import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import 'budget_date_tile.dart';
import 'budget_draft.dart';
import 'series_edit.dart';

const _repeatLabels = {
  'weekly': 'Weekly',
  'monthly': 'Monthly',
  'installment': 'Installment',
};

Widget buildBudgetRepeatSection(
  BuildContext context,
  BudgetDraft d,
  VoidCallback update,
) {
  final theme = Theme.of(context);
  if (d.initial != null) return seriesEdit(context, d, update);
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 8,
    children: [
      const SizedBox(height: 2),
      Text(
        context.tr('Repeat automatically (optional)'),
        style: theme.textTheme.labelLarge,
      ),
      Text(
        context.tr('Leave unselected for a one-time expense.'),
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final entry in _repeatLabels.entries)
            ChoiceChip(
              label: Text(context.tr(entry.value)),
              selected: d.frequency == entry.key,
              onSelected: (on) {
                d.frequency = on ? entry.key : null;
                d.end = null;
                d.ongoing = false;
                update();
              },
            ),
        ],
      ),
      if (d.frequency == 'monthly')
        SwitchListTile(
          title: Text(context.tr('Until cancelled')),
          value: d.ongoing,
          onChanged: (v) {
            d.ongoing = v;
            d.end = null;
            update();
          },
        ),
      if (d.frequency != null && !d.ongoing) ...[
        budgetDateTile(
          context,
          label: 'End date',
          subtitle: 'Last payment date',
          value: d.end,
          initialDate: d.end ?? d.date,
          firstDate: d.date,
          lastDate: DateTime(2100, 12, 31),
          allowClear: true,
          onChanged: (v) {
            d.end = v;
            update();
          },
        ),
        if (d.end == null)
          TextFormField(
            initialValue: d.count,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: context.tr('Payments (2–520)'),
            ),
            onChanged: (v) => d.count = v,
          )
        else
          Text('${context.tr("Payments")} • ${d.length}'),
        Text(
          context.tr('Amount per payment. Only the first can start paid.'),
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    ],
  );
}

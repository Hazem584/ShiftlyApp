import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import '../../domain/budget_math.dart';
import 'budget_draft.dart';

Widget budgetDates(BuildContext context, BudgetDraft d, VoidCallback update) {
  final y = d.date.year, m = d.date.month;
  Widget pick(
    String label,
    DateTime? value,
    void Function(DateTime?) change, {
    bool month = false,
    bool end = false,
  }) => Row(
    children: [
      Expanded(
        child: TextButton.icon(
          icon: const Icon(Icons.calendar_today_outlined, size: 16),
          label: Text('${context.tr(label)}  ${value == null ? "—" : isoDay(value)}'),
          onPressed: () async {
            final date = await showDatePicker(
              context: context,
              useRootNavigator: false,
              initialDate: (value ?? d.date).year > 2100 ? DateTime(2100, 12, 31) : value ?? d.date,
              firstDate: month
                  ? DateTime(y, m)
                  : end
                  ? d.date
                  : DateTime(2020),
              lastDate: month ? DateTime(y, m + 1, 0) : DateTime(2100, 12, 31),
            );
            if (date != null && context.mounted) {
              change(date);
              update();
            }
          },
        ),
      ),
      if (!month && value != null)
        IconButton(
          onPressed: () {
            change(null);
            update();
          },
          icon: const Icon(Icons.close),
        ),
    ],
  );
  return Column(
    children: [
      pick('Expense date', d.date, (v) {
        d.date = v!;
        d.end = null;
      }, month: true),
      pick('Due date', d.due, (v) => d.due = v),
      if (d.initial == null) ...[
        Wrap(
          spacing: 6,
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
        ),
        if (d.frequency != null) ...[
          pick('End date', d.end, (v) => d.end = v, end: true),
          if (d.end == null)
            TextFormField(
              initialValue: d.count,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: context.tr('Payments (2–520)')),
              onChanged: (v) => d.count = v,
            )
          else
            Text('${context.tr("Payments")} • ${d.length}'),
          Text(context.tr('Amount per payment. Only the first can start paid.')),
        ],
      ] else if (d.initial?.seriesId != null)
        SwitchListTile(
          title: Text(context.tr('Also edit future unpaid payments')),
          value: d.following,
          onChanged: (v) {
            d.following = v;
            update();
          },
        ),
    ],
  );
}

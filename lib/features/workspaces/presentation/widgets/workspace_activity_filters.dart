import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

const _filters = [
  ('', 'All'),
  ('PAYROLL', 'Payroll'),
  ('SHIFTS', 'Shifts'),
  ('LEAVES', 'Leaves'),
  ('HOLIDAYS', 'Public holidays'),
  ('DOCUMENTS', 'Documents & contracts'),
];
Widget workspaceActivityFilters(
  BuildContext context,
  String category,
  ValueChanged<String> onCategory,
) {
  return Wrap(
    spacing: 8,
    runSpacing: 6,
    children: [
      for (final (value, label) in _filters)
        ChoiceChip(
          label: Text(context.tr(label)),
          selected: category == value,
          onSelected: (_) => onCategory(value),
        ),
    ],
  );
}

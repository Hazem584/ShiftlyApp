import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

Widget buildPayrollEntriesFilterChips({
  required BuildContext context,
  required String filter,
  required ValueChanged<String> onFilterChanged,
}) => Wrap(
  spacing: 8,
  runSpacing: 8,
  children: [
    for (final f in const [
      ('ALL', 'All'),
      ('PENDING', 'Pending'),
      ('ADVANCE', 'Salary advances'),
      ('BONUS', 'Bonuses'),
      ('PENALTY', 'Penalties'),
    ])
      ChoiceChip(
        label: Text(context.tr(f.$2)),
        selected: filter == f.$1,
        onSelected: (_) => onFilterChanged(f.$1),
      ),
  ],
);

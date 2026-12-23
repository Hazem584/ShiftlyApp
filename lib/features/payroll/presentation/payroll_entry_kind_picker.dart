import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

Widget payrollEntryKindPicker(
  BuildContext context,
  String kind,
  bool saving,
  ValueChanged<String> select,
) => Wrap(
  spacing: 8,
  runSpacing: 6,
  children: [
    for (final k in const [
      ('BONUS', 'Bonus'),
      ('PENALTY', 'Administrative penalty'),
      ('ADVANCE', 'Salary advance'),
    ])
      ChoiceChip(
        label: Text(context.tr(k.$2)),
        selected: kind == k.$1,
        onSelected: saving ? null : (_) => select(k.$1),
      ),
  ],
);

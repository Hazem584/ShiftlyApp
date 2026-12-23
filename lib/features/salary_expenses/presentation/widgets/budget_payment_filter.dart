import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

Widget budgetPaymentFilter(
  BuildContext context,
  bool? paid,
  ValueChanged<bool?> select,
) => Wrap(
  spacing: 8,
  runSpacing: 8,
  children: [
    for (final p in <bool?>[null, true, false])
      ChoiceChip(
        label: Text(
          context.tr(
            p == null
                ? 'All'
                : p
                ? 'Paid'
                : 'Planned',
          ),
        ),
        selected: paid == p,
        onSelected: (_) => select(p),
      ),
  ],
);

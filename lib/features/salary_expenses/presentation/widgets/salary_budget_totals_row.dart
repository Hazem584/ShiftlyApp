import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

Widget buildSalaryBudgetTotalsRow(
  BuildContext context, {
  required String netPayableText,
  required String totalExpensesText,
  required Color accent,
}) {
  final theme = Theme.of(context);
  return Row(
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.tr('Cycle budget'), style: theme.textTheme.labelSmall),
            Text(
              netPayableText,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              context.tr('Total allocated'),
              style: theme.textTheme.labelSmall,
            ),
            Text(
              '-$totalExpensesText',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: accent,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

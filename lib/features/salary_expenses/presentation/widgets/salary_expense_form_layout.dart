import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

Widget buildExpenseSheetHeader(BuildContext context, {required bool isEdit}) {
  final theme = Theme.of(context);
  return Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 2,
          children: [
            Text(
              context.tr(isEdit ? 'Edit expense' : 'Add expense'),
              style: theme.textTheme.titleLarge,
            ),
            Text(
              context.tr(
                'Personal budget only — does not change your payslip.',
              ),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      const CloseButton(),
    ],
  );
}

Widget buildExpensePaidSwitch(
  BuildContext context, {
  required bool paid,
  required ValueChanged<bool> onChanged,
}) {
  final colors = Theme.of(context).colorScheme;
  return Material(
    color: colors.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
      side: BorderSide(color: colors.outlineVariant),
    ),
    clipBehavior: Clip.antiAlias,
    child: SwitchListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      title: Text(context.tr(paid ? 'Already paid' : 'Pay later')),
      subtitle: Text(
        context.tr(
          paid ? 'Counted as paid now' : 'Saved as an upcoming planned expense',
        ),
      ),
      value: paid,
      onChanged: onChanged,
    ),
  );
}

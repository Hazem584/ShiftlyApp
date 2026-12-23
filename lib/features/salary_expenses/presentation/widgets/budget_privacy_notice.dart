import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

Widget budgetPrivacyNotice(BuildContext context) {
  final theme = Theme.of(context);
  final colors = theme.colorScheme;
  return Row(
    children: [
      Icon(Icons.lock_outline_rounded, size: 15, color: colors.primary),
      const SizedBox(width: 6),
      Expanded(
        child: Text(
          context.tr(
            'Personal only — hidden from managers and does not change your payslip',
          ),
          style: theme.textTheme.labelSmall?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
      ),
    ],
  );
}

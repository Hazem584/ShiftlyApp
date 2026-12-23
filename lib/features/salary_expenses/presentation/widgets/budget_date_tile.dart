import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import '../../domain/budget_math.dart';

Widget budgetDateTile(
  BuildContext context, {
  required String label,
  required String subtitle,
  required DateTime? value,
  required DateTime initialDate,
  required DateTime firstDate,
  required DateTime lastDate,
  required bool allowClear,
  required ValueChanged<DateTime?> onChanged,
}) {
  final theme = Theme.of(context);
  final colors = theme.colorScheme;
  return DecoratedBox(
    decoration: BoxDecoration(
      color: colors.surface,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: colors.outlineVariant),
    ),
    child: InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () async {
        final date = await showDatePicker(
          context: context,
          useRootNavigator: false,
          initialDate: initialDate.year > 2100
              ? DateTime(2100, 12, 31)
              : initialDate,
          firstDate: firstDate,
          lastDate: lastDate,
        );
        if (date != null && context.mounted) onChanged(date);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Icon(
              Icons.calendar_today_outlined,
              size: 18,
              color: colors.primary,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.tr(label), style: theme.textTheme.bodyMedium),
                  Text(
                    context.tr(subtitle),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              value == null ? context.tr('Not set') : isoDay(value),
              style: theme.textTheme.labelLarge?.copyWith(
                color: value == null ? colors.onSurfaceVariant : colors.primary,
              ),
            ),
            if (allowClear && value != null)
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.close, size: 18),
                onPressed: () => onChanged(null),
              ),
          ],
        ),
      ),
    ),
  );
}

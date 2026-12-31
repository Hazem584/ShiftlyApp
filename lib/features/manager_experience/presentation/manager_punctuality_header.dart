import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/widgets/animated_number_text.dart';

Widget managerPunctualityHeader(
  BuildContext context, {
  required int rate,
  required Color badgeColor,
}) {
  final theme = Theme.of(context);
  return Row(
    children: [
      Icon(Icons.verified_outlined, size: 20, color: theme.colorScheme.primary),
      const SizedBox(width: 8),
      Expanded(
        child: Text(
          context.tr('Monthly punctuality'),
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: badgeColor.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(999),
        ),
        child: AnimatedNumberText(
          value: rate.toDouble(),
          format: (v) => '${v.round()}%',
          style: theme.textTheme.labelLarge?.copyWith(
            color: badgeColor,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    ],
  );
}

import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/theme/app_palette.dart';
import 'package:shiftly/core/widgets/animated_number_text.dart';

Widget topPunctualEmployee(BuildContext context, String fullName, num rate) {
  final palette = AppPalette.of(context);
  final theme = Theme.of(context);
  return Row(
    children: [
      Icon(Icons.emoji_events_outlined, size: 20, color: Colors.amber.shade700),
      const SizedBox(width: 8),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.tr('Top punctual employee'),
              style: theme.textTheme.labelSmall?.copyWith(
                color: palette.textSecondary,
              ),
            ),
            Text(
              fullName,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
      AnimatedNumberText(
        value: rate.toDouble(),
        format: (v) => '${v.round()}%',
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.w800,
        ),
      ),
    ],
  );
}

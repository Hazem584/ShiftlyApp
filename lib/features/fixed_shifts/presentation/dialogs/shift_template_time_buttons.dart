import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/theme/app_palette.dart';
import 'package:shiftly/core/utils/clock_time.dart';

import 'shift_template_time_card.dart';

Widget buildTemplateTimeButtons({
  required BuildContext context,
  required TimeOfDay start,
  required TimeOfDay end,
  required bool saving,
  required void Function(bool) onPickTime,
}) {
  final locale = Localizations.localeOf(context).toString();
  final startMinutes = start.hour * 60 + start.minute;
  var endMinutes = end.hour * 60 + end.minute;
  if (endMinutes <= startMinutes) endMinutes += 24 * 60;
  final durationMinutes = endMinutes - startMinutes;
  final hours = durationMinutes ~/ 60;
  final mins = durationMinutes % 60;
  final durationLabel = mins == 0 ? '${hours}h' : '${hours}h ${mins}m';
  final palette = AppPalette.of(context);
  final theme = Theme.of(context);

  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          Expanded(
            child: templateTimeCard(
              context,
              icon: Icons.login_rounded,
              label: context.tr('Starts'),
              value: ClockTime.format(start.hour, start.minute, locale: locale),
              onTap: saving ? null : () => onPickTime(true),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: templateTimeCard(
              context,
              icon: Icons.logout_rounded,
              label: context.tr('Ends'),
              value: ClockTime.format(end.hour, end.minute, locale: locale),
              onTap: saving ? null : () => onPickTime(false),
            ),
          ),
        ],
      ),
      const SizedBox(height: 8),
      Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: palette.field,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            durationLabel,
            style: theme.textTheme.labelSmall?.copyWith(
              color: palette.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    ],
  );
}

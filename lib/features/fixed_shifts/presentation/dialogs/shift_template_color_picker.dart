import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/theme/app_palette.dart';
import 'package:shiftly/core/utils/clock_time.dart';
import 'package:shiftly/features/fixed_shifts/presentation/utils/shift_templates_formatters.dart';

const templatePresetColors = [
  '#2563EB',
  '#0F766E',
  '#7C3AED',
  '#C2410C',
  '#BE123C',
  '#334155',
];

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
            child: _timeCard(
              context,
              icon: Icons.login_rounded,
              label: context.tr('Starts'),
              value: ClockTime.format(
                start.hour,
                start.minute,
                locale: locale,
              ),
              onTap: saving ? null : () => onPickTime(true),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _timeCard(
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

Widget _timeCard(
  BuildContext context, {
  required IconData icon,
  required String label,
  required String value,
  required VoidCallback? onTap,
}) {
  final palette = AppPalette.of(context);
  final theme = Theme.of(context);
  return InkWell(
    borderRadius: BorderRadius.circular(14),
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: palette.field,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: palette.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: palette.textSecondary),
              const SizedBox(width: 5),
              Text(
                label,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: palette.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    ),
  );
}

Widget buildTemplateColorPicker({
  required BuildContext context,
  required String colorValue,
  required bool saving,
  required ValueChanged<String> onColorChanged,
}) {
  final colors = [
    if (!templatePresetColors.contains(colorValue)) colorValue,
    ...templatePresetColors,
  ];
  return Semantics(
    label: context.tr('Template color'),
    child: Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        for (final value in colors)
          InkWell(
            customBorder: const CircleBorder(),
            onTap: saving ? null : () => onColorChanged(value),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: shiftTemplatesScreenColor(value),
                shape: BoxShape.circle,
                border: colorValue == value
                    ? Border.all(
                        color: Theme.of(context).colorScheme.onSurface,
                        width: 2.5,
                      )
                    : null,
              ),
              child: colorValue == value
                  ? const Icon(
                      Icons.check_rounded,
                      size: 18,
                      color: Colors.white,
                    )
                  : null,
            ),
          ),
      ],
    ),
  );
}

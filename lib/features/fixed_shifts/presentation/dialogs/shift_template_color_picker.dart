import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/fixed_shifts/presentation/utils/shift_templates_formatters.dart';

export 'shift_template_time_buttons.dart';

const templatePresetColors = [
  '#2563EB',
  '#0F766E',
  '#7C3AED',
  '#C2410C',
  '#BE123C',
  '#334155',
];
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

import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/theme/app_palette.dart';

Widget attendanceRuleSelector(
  BuildContext context,
  String keyPrefix,
  String selected,
  List<(String, String)> options,
  bool disabled,
  ValueChanged<String> onSelect,
) {
  final palette = AppPalette.of(context);
  final theme = Theme.of(context);
  return Container(
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(
      color: palette.field,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: palette.borderColor),
    ),
    child: Row(
      children: [
        for (final item in options)
          Expanded(
            child: MouseRegion(
              cursor: disabled
                  ? SystemMouseCursors.basic
                  : SystemMouseCursors.click,
              child: GestureDetector(
                key: Key('$keyPrefix-${item.$1}'),
                behavior: HitTestBehavior.opaque,
                onTap: disabled ? null : () => onSelect(item.$1),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  padding: const EdgeInsets.symmetric(
                    vertical: 9,
                    horizontal: 6,
                  ),
                  decoration: BoxDecoration(
                    color: selected == item.$1
                        ? palette.surface
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Text(
                    context.tr(item.$2),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: selected == item.$1
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: selected == item.$1
                          ? theme.colorScheme.primary
                          : palette.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

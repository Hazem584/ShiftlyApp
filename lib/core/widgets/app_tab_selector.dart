import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/theme/app_palette.dart';
import 'package:shiftly/core/theme/app_theme.dart';
import 'package:shiftly/core/utils/app_haptics.dart';

/// Tabs with wrapping labels and accessible touch targets.
class AppTabSelector extends StatelessWidget {
  const AppTabSelector({
    required this.labels,
    required this.selectedIndex,
    required this.onSelected,
    this.labelKeys,
    this.highlight = false,
    super.key,
  });

  final List<String> labels;
  final List<Key>? labelKeys;
  final int selectedIndex;
  final bool highlight;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: AppPalette.of(context).field,
      borderRadius: BorderRadius.circular(AppRadii.m),
    ),
    child: Padding(
      padding: const EdgeInsets.all(4),
      child: LayoutBuilder(
        builder: (context, box) {
          final stacked =
              box.maxWidth <
              labels.length * MediaQuery.textScalerOf(context).scale(80);
          return Flex(
            direction: stacked ? Axis.vertical : Axis.horizontal,
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: stacked
                ? CrossAxisAlignment.stretch
                : CrossAxisAlignment.start,
            children: [
              for (var index = 0; index < labels.length; index++)
                Flexible(
                  flex: stacked ? 0 : 1,
                  fit: FlexFit.tight,
                  child: Semantics(
                    selected: selectedIndex == index,
                    child: TextButton(
                      onPressed: () {
                        hapticSelection();
                        onSelected(index);
                      },
                      style: TextButton.styleFrom(
                        minimumSize: const Size(48, 48),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 12,
                        ),
                        foregroundColor: selectedIndex == index
                            ? highlight
                                  ? Theme.of(context).colorScheme.onPrimary
                                  : AppPalette.of(context).ink
                            : AppPalette.of(context).textSecondary,
                        backgroundColor: selectedIndex == index
                            ? highlight
                                  ? Theme.of(context).colorScheme.primary
                                  : AppPalette.of(context).surface
                            : Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadii.s),
                        ),
                      ),
                      child: Text(
                        context.tr(labels[index]),
                        key: labelKeys?[index],
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    ),
  );
}

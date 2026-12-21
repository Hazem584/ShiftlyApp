import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

class RefreshProgressBar extends StatelessWidget {
  const RefreshProgressBar({required this.visible, super.key});
  final bool visible;

  @override
  Widget build(BuildContext context) {
    if (!visible) return const SizedBox.shrink();
    final colors = Theme.of(context).colorScheme;
    final label = context.tr('Updating…');
    return Semantics(
      liveRegion: true,
      label: label,
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: MediaQuery.disableAnimationsOf(context)
            ? Text(label, style: Theme.of(context).textTheme.labelMedium)
            : LinearProgressIndicator(
                minHeight: 3,
                color: colors.primary,
                borderRadius: BorderRadius.circular(4),
              ),
      ),
    );
  }
}

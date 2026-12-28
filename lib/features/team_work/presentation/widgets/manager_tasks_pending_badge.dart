import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/widgets/motion_helpers.dart';

class ManagerTasksPendingBadge extends StatelessWidget {
  const ManagerTasksPendingBadge({super.key, required this.totalCount});
  final int totalCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final badgeColor = totalCount > 0
        ? theme.colorScheme.primary
        : const Color(0xFF34D399);
    final badgeText = totalCount > 0
        ? context.tr('{count} pending', {'count': '$totalCount'})
        : context.tr('All caught up');
    return AnimatedContainer(
      duration: motionDuration(context, 240),
      curve: Curves.easeOutCubic,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: badgeColor.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: AnimatedSwitcher(
        duration: motionDuration(context, 200),
        child: Text(
          badgeText,
          key: ValueKey(badgeText),
          style: theme.textTheme.labelSmall?.copyWith(
            color: badgeColor,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

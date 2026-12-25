import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/utils/app_haptics.dart';

class ManagerTasksFilterBar extends StatelessWidget {
  const ManagerTasksFilterBar({
    super.key,
    required this.totalCount,
    required this.urgentCount,
    required this.correctionCount,
    required this.leaveCount,
    required this.lateCount,
    required this.selected,
    required this.onSelected,
  });

  final int totalCount, urgentCount, correctionCount, leaveCount, lateCount;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final badgeColor = totalCount > 0
        ? colors.primary
        : const Color(0xFF34D399);
    final badgeText = totalCount > 0
        ? context.tr('{count} pending', {'count': '$totalCount'})
        : context.tr('All caught up');
    final chips = <(String, String)>[
      ('ALL', '${context.tr('All')} ($totalCount)'),
      if (urgentCount > 0 || selected == 'URGENT')
        ('URGENT', '${context.tr('Urgent')} ($urgentCount)'),
      if (correctionCount > 0 || selected == 'CORRECTION')
        ('CORRECTION', '${context.tr('Corrections')} ($correctionCount)'),
      if (leaveCount > 0 || selected == 'LEAVE')
        ('LEAVE', '${context.tr('Leave')} ($leaveCount)'),
      if (lateCount > 0 || selected == 'LATE')
        ('LATE', '${context.tr('Late')} ($lateCount)'),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            Text(
              context.tr('Attendance follow-up'),
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: badgeColor.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                badgeText,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: badgeColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        if (totalCount > 0) ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (value, label) in chips)
                ChoiceChip(
                  label: Text(label),
                  selected: selected == value,
                  onSelected: (_) {
                    hapticSelection();
                    onSelected(value);
                  },
                  visualDensity: VisualDensity.compact,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
            ],
          ),
        ],
      ],
    );
  }
}

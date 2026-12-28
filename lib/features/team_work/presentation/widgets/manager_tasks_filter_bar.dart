import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/utils/app_haptics.dart';
import 'package:shiftly/features/team_work/presentation/widgets/manager_tasks_pending_badge.dart';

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
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            ManagerTasksPendingBadge(totalCount: totalCount),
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

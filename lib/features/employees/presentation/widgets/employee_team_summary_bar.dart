import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/utils/app_haptics.dart';
import 'package:shiftly/core/widgets/animated_number_text.dart';
import 'package:shiftly/core/widgets/motion_helpers.dart';
import 'package:shiftly/features/employees/domain/repositories/employee_repository.dart';

import 'employee_summary_items.dart';

class EmployeeTeamSummaryBar extends StatelessWidget {
  const EmployeeTeamSummaryBar({
    super.key,
    required this.summary,
    required this.selected,
    required this.onSelected,
  });

  final EmployeeTeamSummary summary;
  final EmployeeAttendanceFilter? selected;
  final ValueChanged<EmployeeAttendanceFilter?> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final items = employeeSummaryItems(summary, colors);
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 8),
      child: Row(
        spacing: 8,
        children: [
          for (final (filter, label, count, icon, accent) in items)
            Expanded(
              child: MergeSemantics(
                child: Material(
                  color: selected == filter
                      ? accent.withValues(alpha: 0.16)
                      : colors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    key: ValueKey('team-summary-${filter.name}'),
                    borderRadius: BorderRadius.circular(14),
                    onTap: () {
                      hapticSelection();
                      onSelected(selected == filter ? null : filter);
                    },
                    child: AnimatedContainer(
                      duration: motionDuration(context, 220),
                      padding: const EdgeInsets.symmetric(
                        vertical: 10,
                        horizontal: 8,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: selected == filter
                              ? accent.withValues(alpha: 0.7)
                              : colors.outlineVariant.withValues(alpha: 0.55),
                        ),
                      ),
                      child: Column(
                        children: [
                          Icon(icon, size: 16, color: accent),
                          const SizedBox(height: 2),
                          AnimatedNumberText(
                            value: count.toDouble(),
                            format: (value) => value.round().toString(),
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: accent,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            context.tr(label),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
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
}

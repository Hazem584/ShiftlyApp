import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shiftly/core/utils/workspace_time.dart';
import 'package:shiftly/core/widgets/motion_helpers.dart';

import 'day_caption.dart';

class EmployeeScheduleDayStrip extends StatelessWidget {
  const EmployeeScheduleDayStrip({
    super.key,
    required this.firstDay,
    required this.lastDay,
    required this.month,
    required this.timezone,
    required this.activeDays,
    this.selected,
    this.onSelect,
  });

  final int firstDay, lastDay;
  final DateTime month;
  final String timezone;
  final Set<int> activeDays;
  final int? selected;
  final ValueChanged<int?>? onSelect;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final colors = Theme.of(context).colorScheme;
    final today = WorkspaceTime.inWorkspace(DateTime.now(), timezone);
    final days = [for (var d = firstDay; d <= lastDay; d++) d];
    return Row(
      key: const Key('employee-schedule-day-strip'),
      children: [
        for (var i = 0; i < days.length; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(
            child: Builder(
              builder: (_) {
                final day = days[i];
                final date = DateTime(month.year, month.month, day);
                final isToday =
                    today.year == month.year &&
                    today.month == month.month &&
                    today.day == day;
                final active = activeDays.contains(day);
                return Semantics(
                  selected: selected == day,
                  button: true,
                  label: DateFormat.yMMMMEEEEd(locale).format(date),
                  child: InkWell(
                    onTap: onSelect == null ? null : () => onSelect!(day),
                    child: AnimatedContainer(
                      duration: motionDuration(context, 220),
                      curve: Curves.easeOutCubic,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: selected == day
                            ? colors.primaryContainer
                            : isToday
                            ? colors.primary.withValues(alpha: 0.14)
                            : colors.surfaceContainerHighest.withValues(
                                alpha: 0.4,
                              ),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: selected == day || isToday
                              ? colors.primary
                              : Colors.transparent,
                        ),
                      ),
                      child: dayCaption(context, date, locale, isToday, active),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ],
    );
  }
}

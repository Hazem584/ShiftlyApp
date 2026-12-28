import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shiftly/core/utils/workspace_time.dart';
import 'package:shiftly/core/widgets/motion_helpers.dart';

class EmployeeScheduleDayStrip extends StatelessWidget {
  const EmployeeScheduleDayStrip({
    super.key,
    required this.firstDay,
    required this.lastDay,
    required this.month,
    required this.timezone,
    required this.activeDays,
  });

  final int firstDay, lastDay;
  final DateTime month;
  final String timezone;
  final Set<int> activeDays;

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
                return AnimatedContainer(
                  duration: motionDuration(context, 220),
                  curve: Curves.easeOutCubic,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: isToday
                        ? colors.primary.withValues(alpha: 0.14)
                        : colors.surfaceContainerHighest.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isToday ? colors.primary : Colors.transparent,
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        DateFormat.E(locale).format(date),
                        maxLines: 1,
                        overflow: TextOverflow.clip,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: isToday
                              ? colors.primary
                              : colors.onSurfaceVariant,
                          fontSize: 10,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$day',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: isToday ? colors.primary : colors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: active ? colors.primary : Colors.transparent,
                        ),
                      ),
                    ],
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

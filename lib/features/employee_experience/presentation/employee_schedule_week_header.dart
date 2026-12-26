import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

class EmployeeScheduleWeekHeader extends StatelessWidget {
  const EmployeeScheduleWeekHeader({
    required this.firstDay,
    required this.lastDay,
    required this.month,
    required this.timezone,
    required this.busy,
    required this.onMove,
    this.onToday,
    super.key,
  });

  final int firstDay;
  final int lastDay;
  final DateTime month;
  final String timezone;
  final bool busy;
  final ValueChanged<int> onMove;
  final VoidCallback? onToday;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: colors.primaryContainer.withValues(alpha: .4),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Icon(Icons.date_range_rounded, color: colors.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '$firstDay–$lastDay ${DateFormat.yMMMM(locale).format(month)}',
              style: Theme.of(context).textTheme.titleSmall
                  ?.copyWith(color: colors.onSurfaceVariant),
            ),
          ),
          if (onToday != null)
            TextButton(
              key: const Key('employee-schedule-today'),
              onPressed: busy ? null : onToday,
              child: Text(context.tr('Today')),
            ),
          IconButton.filledTonal(
            tooltip: context.tr('Previous week'),
            onPressed: busy ? null : () => onMove(-1),
            icon: const Icon(Icons.chevron_left),
          ),
          IconButton.filledTonal(
            tooltip: context.tr('Next week'),
            onPressed: busy ? null : () => onMove(1),
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
  }
}

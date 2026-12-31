import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import 'pick_week.dart';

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
    Widget arrow(int delta) => IconButton(
      tooltip: context.tr(delta < 0 ? 'Previous week' : 'Next week'),
      onPressed: busy ? null : () => onMove(delta),
      icon: CircleAvatar(
        radius: 15,
        backgroundColor: colors.primaryContainer,
        child: Icon(
          delta < 0 ? Icons.chevron_left : Icons.chevron_right,
          size: 19,
          color: colors.onPrimaryContainer,
        ),
      ),
    );
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                DateFormat.yMMMM(locale).format(month),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            if (onToday != null)
              TextButton(
                key: const Key('employee-schedule-today'),
                onPressed: busy ? null : onToday,
                child: Text(context.tr('Today')),
              ),
            IconButton(
              tooltip: context.tr('Choose date'),
              onPressed: busy
                  ? null
                  : () => pickWeek(context, month, firstDay, onMove),
              icon: const Icon(Icons.calendar_month_outlined, size: 21),
            ),
          ],
        ),
        Row(
          children: [
            arrow(-1),
            Expanded(
              child: Text(
                '$firstDay–$lastDay ${DateFormat.MMM(locale).format(month)}',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
            arrow(1),
          ],
        ),
      ],
    );
  }
}

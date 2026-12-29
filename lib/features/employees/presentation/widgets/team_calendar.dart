import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import '../cubit/team_month_cubit.dart';
import 'day_label.dart';

List<Widget> teamCalendar(BuildContext ctx, MonthView s) {
  final now = s.current!, old = s.prior!, info = s.info!;
  final theme = Theme.of(ctx), colors = theme.colorScheme;
  String presence(MonthStats a) => rateText(a.attended, a.attended + a.absent);
  String punctual(MonthStats a) => rateText(a.attended - a.late, a.attended);
  Widget metric(String name, String value, String prev) => ListTile(
    dense: true,
    title: Text(ctx.tr(name)),
    subtitle: Text(ctx.tr('Previous month · {value}', {'value': prev})),
    trailing: Text(value, style: theme.textTheme.titleMedium),
  );
  final first = MaterialLocalizations.of(ctx).firstDayOfWeekIndex;
  final days = {
    for (final d in now.days) DateTime.parse(d.date).day: d.entry.status.name,
  };
  final labels = MaterialLocalizations.of(ctx).narrowWeekdays;
  final palette = {
    'present': colors.primaryContainer,
    'late': colors.tertiaryContainer,
    'absent': colors.errorContainer,
    'leave': colors.secondaryContainer,
    'weekOff': colors.surfaceContainerHighest,
  };
  return [
    Text(ctx.tr('Attendance by day'), style: theme.textTheme.titleMedium),
    if (days.isEmpty)
      Text(ctx.tr('No activity this month'))
    else ...[
      GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 7,
        mainAxisSpacing: 3,
        crossAxisSpacing: 3,
        children: [
          for (int i = 0; i < 7; i++)
            Center(child: Text(labels[(first + i) % 7])),
          for (int i = 0; i < (s.month.weekday - first) % 7; i++)
            const SizedBox(),
          for (
            int i = 1;
            i <= DateUtils.getDaysInMonth(s.month.year, s.month.month);
            i++
          )
            Tooltip(
              message: days[i] == null ? '—' : dayLabel(ctx, days[i]!),
              child: Material(
                color: palette[days[i]] ?? colors.surface,
                borderRadius: BorderRadius.circular(9),
                child: Center(child: FittedBox(child: Text('$i'))),
              ),
            ),
        ],
      ),
      Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          for (final label in days.values.toSet())
            Chip(
              backgroundColor: palette[label],
              label: Text(dayLabel(ctx, label)),
            ),
        ],
      ),
    ],
    metric('Attendance rate', presence(now), presence(old)),
    metric('On-time rate', punctual(now), punctual(old)),
    metric('Days absent', '${now.absent}', '${old.absent}'),
    metric(
      'Recorded hours',
      durationText(now.worked),
      durationText(old.worked),
    ),
    metric(
      'Recorded overtime',
      durationText(now.extra),
      durationText(old.extra),
    ),
    ListTile(
      title: Text(ctx.tr('Completed tasks created this month')),
      trailing: Text('${info["completed"]} / ${info["tasks"]}'),
    ),
  ];
}

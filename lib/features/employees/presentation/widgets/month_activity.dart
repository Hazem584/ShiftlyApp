import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/utils/workspace_time.dart';

import '../cubit/team_month_cubit.dart';
import 'day_label.dart';

List<Widget> monthActivity(BuildContext ctx, MonthView s, String zone) {
  final info = s.info!;
  String date(String time) => WorkspaceTime.dateKey(DateTime.parse(time), zone);
  final events = <({String day, String title, IconData icon})>[
    for (final d in s.current!.days)
      (
        day: d.date,
        title: dayLabel(ctx, d.entry.status.name),
        icon: Icons.event_available,
      ),
    for (final task in info['recent'])
      (
        day: date(task['createdAt']),
        title: '${ctx.tr("Task created")} · ${task["title"]}',
        icon: Icons.task_alt,
      ),
  ]..sort((a, b) => b.day.compareTo(a.day));
  return [
    Text(ctx.tr('Only you can see these notes')),
    for (final note in info['notes'])
      Card(
        child: ListTile(
          title: Text(note['body']),
          subtitle: Text(date(note['createdAt'])),
        ),
      ),
    Text(
      ctx.tr('Expired or due within 30 days'),
      style: Theme.of(ctx).textTheme.titleMedium,
    ),
    if ((info['documents'] as List).isEmpty) Text(ctx.tr('No expiry alerts')),
    for (final doc in info['documents'])
      ListTile(
        leading: const Icon(Icons.warning_amber),
        title: Text(doc['title']),
        subtitle: Text(doc['expiresAt'].toString().substring(0, 10)),
      ),
    Text(
      ctx.tr('Monthly activity'),
      style: Theme.of(ctx).textTheme.titleMedium,
    ),
    if (events.isEmpty) Text(ctx.tr('No activity this month')),
    for (final e in events)
      ListTile(
        leading: Icon(e.icon),
        title: Text(e.title),
        subtitle: Text(e.day),
      ),
  ];
}

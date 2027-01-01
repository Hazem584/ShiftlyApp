import 'package:flutter/material.dart';

import 'package:shiftly/core/localization/app_localizations.dart';

import '../domain/team_data.dart';

Widget teamStats(BuildContext context, TeamData team) {
  final group = team.tracked;
  final present = group.where((p) => rows(p['today']).isNotEmpty).length;
  final late = group
      .where((p) => rows(p['today']).any((r) => r['late'] > 0))
      .length;
  final due = group
      .where((p) => !['off', 'upcoming', 'leave'].contains(p['state']))
      .length;
  String ratio(int n, int total) =>
      total == 0 ? '—' : '${(n * 100 / total).round()}%';
  String hours(String period, String key) =>
      (team.minutes(period, key) / 60).toStringAsFixed(1);
  return ListView(
    padding: const EdgeInsets.all(20),
    children: [
      Text("${team.json['date']} · ${team.zone}"),
      if (team.more || team.page > 1) Text(context.tr('Current page')),
      for (final pair in [
        ('Attendance rate', ratio(present, due)),
        ('On time', ratio(present - late, present)),
        ('Late', '$late'),
        (
          'Absent',
          group.where((p) => p['state'] == 'absent').length.toString(),
        ),
        (
          'On break',
          group.where((p) => p['state'] == 'break').length.toString(),
        ),
      ])
        Card(
          child: ListTile(
            title: Text(context.tr(pair.$1)),
            trailing: Text(
              pair.$2,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        ),
      const SizedBox(height: 14),
      Text(context.tr('Last 7 days vs previous 7 · completed shifts')),
      for (final key in ['minutes', 'overtime'])
        ListTile(
          title: Text(
            context.tr(key == 'minutes' ? 'Hours worked' : 'Overtime hours'),
          ),
          subtitle: Text(
            "${hours('week', key)} / ${hours('previous', key)}",
            textDirection: TextDirection.ltr,
          ),
        ),
    ],
  );
}

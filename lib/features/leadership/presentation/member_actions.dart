import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:uuid/uuid.dart';

import '../domain/team_data.dart';
import 'team_commands.dart';

Widget memberActions(BuildContext context, TeamData team, Data p) {
  final path = punchPath(p);
  return Wrap(
    spacing: 8,
    runSpacing: 6,
    children: [
      if (path != null)
        FilledButton.tonal(
          onPressed: () => punch(context, team, [p], path == 'clock-in'),
          child: Text(
            context.tr(path == 'clock-in' ? 'Check in' : 'Check out'),
          ),
        ),
      if (has(p, 'tasks.assign'))
        OutlinedButton(
          onPressed: () async {
            final title = await ask(context, 'Task title');
            if (title != null && context.mounted) {
              await sendJobs(context, [
                (p, 'tasks', {'title': title}),
              ], 'Assign task');
            }
          },
          child: Text(context.tr('Assign task')),
        ),
      if (has(p, 'shifts.assign'))
        OutlinedButton(
          onPressed: () async {
            final id = await template(context, team);
            if (id == null || !context.mounted) return;
            final today = DateTime.parse(team.json['date']);
            final date = await showDatePicker(
              context: context,
              firstDate: today,
              lastDate: DateTime(today.year + 2),
              initialDate: today,
            );
            if (date == null || !context.mounted) return;
            final reason = await ask(
              context,
              'Reason for shift change',
              min: 5,
            );
            if (reason == null || !context.mounted) return;
            await sendJobs(context, [
              (
                p,
                'shifts',
                {
                  'date': date.toIso8601String().substring(0, 10),
                  'reason': reason,
                  'clientId': const Uuid().v4(),
                  'templateId': id,
                },
              ),
            ], 'Assign shift');
          },
          child: Text(context.tr('Assign shift')),
        ),
    ],
  );
}

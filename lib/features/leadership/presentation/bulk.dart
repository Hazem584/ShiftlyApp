import 'package:flutter/material.dart';

import 'package:shiftly/core/localization/app_localizations.dart';

import '../domain/team_data.dart';
import 'team_commands.dart';

Future<void> bulk(BuildContext context, TeamData team) async {
  var enter = true;
  final selected = <String>{};
  final ok = await showDialog<bool>(
    context: context,
    builder: (c) => StatefulBuilder(
      builder: (c, update) {
        final people = team.people.where((p) {
          final path = punchPath(p);
          return path != null && enter == (path == 'clock-in');
        }).toList();
        return AlertDialog(
          scrollable: true,
          title: Text(c.tr('Bulk attendance')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Wrap(
                children: [
                  for (final flag in [true, false])
                    ChoiceChip(
                      label: Text(c.tr(flag ? 'Check in' : 'Check out')),
                      selected: enter == flag,
                      onSelected: (_) => update(() {
                        enter = flag;
                        selected.clear();
                      }),
                    ),
                ],
              ),
              if (people.isEmpty) Text(c.tr('No eligible employees')),
              for (final p in people)
                CheckboxListTile(
                  value: selected.contains(p['id']),
                  title: Text(p['name'] ?? '—'),
                  subtitle: Text(p['shift'] ?? ''),
                  onChanged: (on) => update(() {
                    if (on == true) {
                      selected.add(p['id']);
                    } else {
                      selected.remove(p['id']);
                    }
                  }),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c),
              child: Text(c.tr('Cancel')),
            ),
            FilledButton(
              onPressed: selected.isEmpty ? null : () => Navigator.pop(c, true),
              child: Text("${c.tr('Review')} (${selected.length})"),
            ),
          ],
        );
      },
    ),
  );
  if (ok == true && context.mounted) {
    await punch(
      context,
      team,
      team.people.where((p) => selected.contains(p['id'])).toList(),
      enter,
    );
  }
}

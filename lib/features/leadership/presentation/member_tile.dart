import 'package:flutter/material.dart';

import 'package:shiftly/core/localization/app_localizations.dart';

import '../domain/team_data.dart';

import 'member_actions.dart';
import 'review_tile.dart';

class MemberTile extends StatelessWidget {
  const MemberTile({super.key, required this.person, required this.team});
  final Data person;
  final TeamData team;
  @override
  Widget build(BuildContext context) {
    final p = person, zone = team.zone;
    final state = const {
      'break': 'On break',
      'present': 'Present',
      'finished': 'Shift completed',
      'leave': 'On leave',
      'off': 'Day off',
      'absent': 'Absent',
      'missing': 'Not checked in',
      'upcoming': 'Upcoming',
    }[p['state']];
    final today = rows(p['today']);
    final late = today.any((r) => (r['late'] ?? 0) > 0);
    final subtitle = [
      if (state != null) context.tr(state),
      if (late) context.tr('Late'),
      if (p['shift'] != null) p['shift'],
    ];
    final colors = Theme.of(context).colorScheme;
    final pay = p['pay'];
    return Card(
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor: late || p['state'] == 'absent'
              ? colors.errorContainer
              : colors.primaryContainer,
          child: const Icon(Icons.person_outline),
        ),
        title: Text(p['name'] ?? '—'),
        subtitle: subtitle.isEmpty ? null : Text(subtitle.join(' · ')),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        childrenPadding: const EdgeInsets.all(14),
        children: [
          if (pay != null)
            Text(
              "${context.tr('Base pay')} · ${pay['amount'] ?? '—'} ${pay['currency']} · ${context.tr(const {'DAILY': 'Daily', 'WEEKLY': 'Weekly', 'MONTHLY': 'Monthly'}[pay['type']] ?? '—')}",
            ),
          for (final r in today) ...[
            if (r['shift'] != null) Text(r['shift']),
            for (final entry in const {
              'start': 'Check in',
              'breakStart': 'Break started',
              'breakEnd': 'Break ended',
              'end': 'Check out',
            }.entries)
              if (r[entry.key] != null)
                ListTile(
                  dense: true,
                  leading: const Icon(Icons.schedule),
                  title: Text(context.tr(entry.value)),
                  subtitle: Text(
                    teamTime(r[entry.key], zone),
                    textDirection: TextDirection.ltr,
                  ),
                ),
            Text(
              "${context.tr('Overtime')} · ${r['overtime']} ${context.tr('min')}",
            ),
          ],
          for (final task in rows(p['tasks']))
            ListTile(
              leading: const Icon(Icons.task_alt),
              title: Text(task['title']),
              subtitle: Text(
                context.tr(
                  const {
                        'OPEN': 'Open',
                        'IN_PROGRESS': 'In progress',
                        'DONE': 'Done',
                        'COMPLETED': 'Completed',
                        'CANCELLED': 'Cancelled',
                      }[task['status']] ??
                      '—',
                ),
              ),
            ),
          memberActions(context, team, p),
        ],
      ),
    );
  }
}

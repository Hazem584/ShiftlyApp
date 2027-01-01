import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/utils/workspace_time.dart';

import '../domain/team_data.dart';
import 'team_commands.dart';

String teamTime(Object? raw, String zone) {
  final dt = DateTime.tryParse('$raw');
  if (dt == null) return '—';
  return DateFormat('dd/MM HH:mm').format(WorkspaceTime.inWorkspace(dt, zone));
}

Widget reviewTile(BuildContext context, (Data, Data) pair, String zone) {
  final (p, r) = pair;
  final kind = r['kind'];
  final label = const {
    'attendance': 'Attendance',
    'leave': 'Leave request',
    'overtime': 'Overtime',
    'correction': 'Attendance correction',
  }[kind]!;
  return Card(
    margin: const EdgeInsets.all(10),
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "${p['name'] ?? '—'} · ${context.tr(label)}",
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Text(
            "${teamTime(r['start'], zone)} → ${teamTime(r['end'], zone)}",
            textDirection: TextDirection.ltr,
          ),
          if (r['reason'] != null) Text(r['reason']),
          if (kind == 'overtime')
            Text(
              "${context.tr('Overtime')} · ${r['overtime']} ${context.tr('min')}",
            ),
          Wrap(
            spacing: 8,
            children: [
              for (final approve in [true, false])
                OutlinedButton(
                  onPressed: () async {
                    final note = approve
                        ? null
                        : await ask(context, 'Rejection reason', min: 3);
                    if ((!approve && note == null) || !context.mounted) return;
                    await sendJobs(context, [
                      (
                        p,
                        "decisions/$kind/${r['id']}",
                        {
                          'decision': approve ? 'APPROVED' : 'REJECTED',
                          'reason': ?note,
                        },
                      ),
                    ], approve ? 'Approve' : 'Reject');
                  },
                  child: Text(context.tr(approve ? 'Approve' : 'Reject')),
                ),
            ],
          ),
        ],
      ),
    ),
  );
}

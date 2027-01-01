import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:uuid/uuid.dart';

import '../domain/team_data.dart';
import 'team_cubit.dart';
import 'team_prompts.dart';

export 'team_prompts.dart';

typedef Job = (Data, String, Data);
Future<void> sendJobs(
  BuildContext context,
  List<Job> jobs,
  String caption,
) async {
  final cubit = context.read<TeamCubit>();
  final messenger = ScaffoldMessenger.of(context);
  final title = context.tr(caption);
  final ok = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(title),
      content: SingleChildScrollView(
        child: Text(jobs.map((e) => e.$1['name'] ?? '—').join('\n')),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(c),
          child: Text(c.tr('Cancel')),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(c, true),
          child: Text(c.tr('Confirm')),
        ),
      ],
    ),
  );
  if (ok != true || cubit.isClosed || cubit.state.busy || !cubit.state.manage) {
    return;
  }
  final done = context.mounted ? context.tr('Action saved') : title;
  final failed = context.mounted ? context.tr('Could not complete for') : title;
  final errors = await cubit.submit(jobs);
  if (messenger.mounted && !cubit.isClosed) {
    messenger.showSnackBar(
      SnackBar(
        content: Text(errors.isEmpty ? done : '$failed ${errors.join(', ')}'),
      ),
    );
  }
}

Future<void> punch(
  BuildContext context,
  TeamData t,
  List<Data> people,
  bool enter,
) async {
  String? choice;
  if (enter && people.any((p) => p['template'] == null)) {
    choice = await template(context, t);
    if (choice == null) return;
  }
  if (!context.mounted) return;
  await sendJobs(context, [
    for (final p in people)
      (
        p,
        punchPath(p)!,
        <String, dynamic>{
          if (enter) ...{
            'templateId': p['template'] ?? choice,
            'clientId': const Uuid().v4(),
          },
        },
      ),
  ], enter ? 'Check in' : 'Check out');
}

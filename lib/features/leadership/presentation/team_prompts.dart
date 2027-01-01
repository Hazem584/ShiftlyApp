import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import '../domain/team_data.dart';

Future<String?> ask(BuildContext context, String label, {int min = 1}) async {
  String input = '';
  return showDialog<String>(
    context: context,
    builder: (c) => StatefulBuilder(
      builder: (c, update) => AlertDialog(
        title: Text(c.tr(label)),
        content: TextField(
          autofocus: true,
          maxLength: 200,
          onChanged: (v) => update(() => input = v.trim()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: Text(c.tr('Cancel')),
          ),
          FilledButton(
            onPressed: input.length < min
                ? null
                : () => Navigator.pop(c, input),
            child: Text(c.tr('Continue')),
          ),
        ],
      ),
    ),
  );
}

Future<String?> template(BuildContext context, TeamData t) =>
    showDialog<String>(
      context: context,
      builder: (c) => SimpleDialog(
        title: Text(c.tr('Choose a shift')),
        children: [
          if (t.templates.isEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(c.tr('No shifts available')),
            ),
          for (final s in t.templates)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(c, s['id']),
              child: Text(s['name']),
            ),
        ],
      ),
    );

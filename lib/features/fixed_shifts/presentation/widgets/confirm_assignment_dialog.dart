import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

Future<bool?> showConfirmAssignmentDialog({
  required BuildContext context,
  required String templateName,
  required String dateKey,
  required String timezone,
}) => showDialog<bool>(
  context: context,
  builder: (c) => AlertDialog(
    title: Text(context.tr('Confirm shift schedule')),
    content: Text(
      context.tr('{value1}\nStart date: {value2}', {
        'value1': templateName,
        'value2': dateKey,
      }),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(c, false),
        child: Text(context.tr('Back')),
      ),
      FilledButton(
        key: const Key('confirm-work-pattern'),
        onPressed: () => Navigator.pop(c, true),
        child: Text(context.tr('Save schedule')),
      ),
    ],
  ),
);

import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

List<Widget> attendanceDayEditorActions(
  BuildContext context, {
  required bool busy,
  required bool manager,
  required VoidCallback onSave,
}) => [
  TextButton(
    onPressed: busy ? null : () => Navigator.pop(context),
    child: Text(context.tr('Cancel')),
  ),
  FilledButton(
    key: const Key('save-attendance-day'),
    onPressed: busy ? null : onSave,
    child: Text(
      context.tr(
        busy
            ? 'Saving…'
            : manager
            ? 'Save attendance'
            : 'Send request',
      ),
    ),
  ),
];

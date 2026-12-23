import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

Future<bool?> confirmJoinCodeRotation(BuildContext context) => showDialog<bool>(
  context: context,
  builder: (dialogContext) => AlertDialog(
    title: Text(context.tr('Generate new join code?')),
    content: Text(
      context.tr(
        'The previous join link and QR code will stop working immediately.',
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(dialogContext).pop(false),
        child: Text(context.tr('Cancel')),
      ),
      FilledButton(
        onPressed: () => Navigator.of(dialogContext).pop(true),
        child: Text(context.tr('Generate')),
      ),
    ],
  ),
);

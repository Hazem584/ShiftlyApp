import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

Future<bool> showDeleteDepartmentDialog(BuildContext context) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(ctx.tr('Delete department')),
      content: Text(
        ctx.tr(
          'Are you sure you want to delete this department? Members will remain in the workspace.',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text(ctx.tr('Cancel')),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(ctx).colorScheme.error,
          ),
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text(ctx.tr('Delete')),
        ),
      ],
    ),
  );
  return confirmed == true;
}

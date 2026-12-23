import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

Future<bool> confirmBudget(BuildContext context, String text) async =>
    await showDialog<bool>(
      useRootNavigator: false,
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.tr(text)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(ctx.tr('Cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(ctx.tr('Confirm')),
          ),
        ],
      ),
    ) ??
    false;

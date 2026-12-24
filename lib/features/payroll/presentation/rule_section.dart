import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

Widget section(
  BuildContext ctx,
  IconData icon,
  String title,
  List<Widget> children, {
  bool highlight = false,
}) {
  final theme = Theme.of(ctx), colors = theme.colorScheme;
  return Card(
    margin: EdgeInsets.zero,
    color: highlight ? colors.primaryContainer : colors.surfaceContainerLow,
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          Row(
            children: [
              Icon(
                icon,
                color: highlight ? colors.onPrimaryContainer : colors.primary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  ctx.tr(title),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          ...children,
        ],
      ),
    ),
  );
}

Widget hint(BuildContext ctx, String text) => Text(
  text,
  style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(
    height: 1.45,
    color: Theme.of(ctx).colorScheme.onSurfaceVariant,
  ),
);

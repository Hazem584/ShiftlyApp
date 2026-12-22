import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

Widget compactReportRows(
  BuildContext context,
  List<DataRow> rows,
  List<String> labels,
) {
  final theme = Theme.of(context);
  return Column(
    children: [
      for (final row in rows)
        ExpansionTile(
          key: row.key,
          tilePadding: EdgeInsets.zero,
          title: row.cells.first.child,
          subtitle: Wrap(
            spacing: 8,
            children: [
              if (labels[1] == 'Clock in') row.cells[1].child,
              Text(context.tr(labels.last)),
              row.cells.last.child,
            ],
          ),
          children: [
            for (var i = 1; i < row.cells.length - 1; i++)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        context.tr(labels[i]),
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Flexible(child: row.cells[i].child),
                  ],
                ),
              ),
          ],
        ),
    ],
  );
}

import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import 'book_csv.dart';
import 'book_cubit.dart';
import 'rule_editor.dart';

Widget bulkBar(
  BuildContext ctx,
  BookCubit c,
  Set<String> ids,
  List<PayData> rows,
  VoidCallback reset,
) => Wrap(
  spacing: 8,
  children: [
    TextButton.icon(
      onPressed: rows.isEmpty ? null : () => bookCsv(ctx, rows),
      icon: const Icon(Icons.download),
      label: const Text('CSV'),
    ),
    if (ids.isNotEmpty) ...[
      TextButton(
        onPressed: () async {
          if (await editRule(ctx, c.repo, c.ws, ids.toList(), c.state.date) ==
              true) {
            if (ctx.mounted) reset();
            await c.load();
          }
        },
        child: Text(ctx.tr('Salary and work policy')),
      ),
      FilledButton(
        onPressed: () async {
          if (await approveBook(ctx, c, ids.toList()) && ctx.mounted) reset();
        },
        child: Text('${ctx.tr("Approve")} (${ids.length})'),
      ),
    ],
  ],
);
Future<bool> approveBook(
  BuildContext ctx,
  BookCubit c,
  List<String> ids,
) async {
  final yes = await showDialog<bool>(
    context: ctx,
    builder: (d) => AlertDialog(
      title: Text(d.tr('Freeze selected pay periods?')),
      content: Text('${c.state.date} • ${ids.length}'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(d),
          child: Text(d.tr('Cancel')),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(d, true),
          child: Text(d.tr('Approve')),
        ),
      ],
    ),
  );
  return yes == true &&
      await c.save('approve', {'date': c.state.date, 'ids': ids});
}

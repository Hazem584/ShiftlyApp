import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import 'book_cubit.dart';
import 'manager_payroll_entries_screen.dart';
import 'rule_fields.dart';

List<Widget> bookHeading(
  BuildContext ctx,
  BookCubit c,
  BookState s,
  bool payments,
  Set<String> selected,
) => [
  Row(
    children: [
      Expanded(
        child: dateField(ctx, 'Work date', s.date, (v) {
          if (!s.busy) {
            selected.clear();
            c.load(v);
          }
        }),
      ),
      IconButton(
        onPressed: s.busy ? null : () => c.load(),
        icon: const Icon(Icons.refresh),
      ),
    ],
  ),
  if (s.busy) const LinearProgressIndicator(),
  if (s.error != null)
    Text(
      ctx.tr(s.error!),
      style: TextStyle(color: Theme.of(ctx).colorScheme.error),
    ),
  if (payments)
    FilledButton.tonalIcon(
      icon: const Icon(Icons.receipt_long),
      label: Text(ctx.tr('Advances, bonuses & penalties')),
      onPressed: () async {
        await Navigator.push(
          ctx,
          MaterialPageRoute<void>(
            builder: (_) => ManagerPayrollEntriesScreen(workspaceId: c.ws),
          ),
        );
        await c.load();
      },
    ),
];

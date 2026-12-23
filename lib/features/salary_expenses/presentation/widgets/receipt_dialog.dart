import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import '../../domain/budget_math.dart';
import '../cubit/salary_expenses_cubit.dart';
import 'receipt_draft.dart';
import 'receipt_input.dart';

Future<void> receiptDialog(BuildContext context, SalaryExpensesCubit c) async {
  final p = c.state.cycle!, d = ReceiptDraft(c);
  var busy = false;
  await showDialog<void>(
    context: context,
    useRootNavigator: false,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, set) {
        Future<void> submit(bool carry) async {
          set(() => busy = true);
          final done = await d.submit(carry);
          if (!ctx.mounted) return;
          if (done) {
            Navigator.pop(ctx);
          } else {
            set(() => busy = false);
          }
        }

        return PopScope(
          canPop: !busy,
          child: AlertDialog(
            scrollable: true,
            title: Text(ctx.tr('Salary and balance')),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(isoDay(p.start)),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(ctx.tr('I received this salary')),
                  value: d.confirm,
                  onChanged: busy ? null : (v) => set(() => d.confirm = v!),
                ),
                if (d.confirm)
                  receiptInput(
                    ctx,
                    'Received amount',
                    d.amount,
                    busy,
                    (v) => d.amount = v,
                  ),
                receiptInput(
                  ctx,
                  'Opening balance',
                  d.opening,
                  busy,
                  (v) => d.opening = v,
                  version: d.version,
                ),
                Text(
                  ctx.tr(
                    'Exclude this salary and enter the balance before cycle expenses.',
                  ),
                ),
                TextButton(
                  onPressed: busy ? null : () => submit(true),
                  child: Text(ctx.tr('Use previous uncommitted balance')),
                ),
                if (d.error != null)
                  Text(
                    ctx.tr(d.error!),
                    style: TextStyle(color: Theme.of(ctx).colorScheme.error),
                  ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: busy ? null : () => Navigator.pop(ctx),
                child: Text(ctx.tr('Cancel')),
              ),
              FilledButton(
                onPressed: busy ? null : () => submit(false),
                child: Text(ctx.tr('Save')),
              ),
            ],
          ),
        );
      },
    ),
  );
}

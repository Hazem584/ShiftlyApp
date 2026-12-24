import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import 'book_cubit.dart';
import 'book_detail.dart';
import 'book_table.dart';

List<Widget> bookRows(
  BuildContext ctx,
  BookCubit c,
  List<PayData> rows,
  bool payments,
  Set<String> selected,
  ValueChanged<String> toggle,
) {
  void show(PayData r) => showPayDetail(ctx, c, r);
  bool wide = MediaQuery.sizeOf(ctx).width >= 920;
  if (wide && c.manager) {
    return bookTable(ctx, rows, payments, selected, toggle, show);
  }
  return [
    for (final r in rows)
      Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => show(r),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                Row(
                  children: [
                    if (c.manager && !payments)
                      Checkbox(
                        value: selected.contains(r['memberId']),
                        onChanged: (_) => toggle(r['memberId']),
                      ),
                    Expanded(
                      child: Text(
                        r['name'],
                        style: Theme.of(ctx).textTheme.titleMedium,
                      ),
                    ),
                    Flexible(child: Text(ctx.tr(r['status']))),
                  ],
                ),
                if (r['rule'] != null) ...[
                  Text(
                    '${ctx.tr(r["rule"]["unit"])} • ${r["rule"]["rate"]} • ${ctx.tr(r["rule"]["cadence"])}',
                  ),
                  Text('${ctx.tr("Payday")}  ${r["dates"]["payday"]}'),
                  Text(
                    '${ctx.tr("Net payable")}  ${cash(r["netPayMonth"])} ${r["month"]["currency"]}',
                    style: Theme.of(ctx).textTheme.titleLarge,
                  ),
                  Text(
                    '${ctx.tr("Disbursed")}  ${cash(r["paid"])}   •   ${ctx.tr("Outstanding")}  ${cash(r["netPayMonth"] - r["paid"])}',
                  ),
                ] else
                  Text(ctx.tr('Missing wage')),
                if ((r['issues'] as List).isNotEmpty)
                  Text((r['issues'] as List).map((a) => ctx.tr(a)).join(' • ')),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: Text(
                    ctx.tr('View details'),
                    style: TextStyle(color: Theme.of(ctx).colorScheme.primary),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
  ];
}

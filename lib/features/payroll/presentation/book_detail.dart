import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import 'book_cubit.dart';
import 'book_payment.dart';
import 'book_slip.dart';
import 'bulk_bar.dart';
import 'pay_day_list.dart';
import 'rule_editor.dart';

Future<void> showPayDetail(
  BuildContext ctx,
  BookCubit c,
  PayData r,
) => showModalBottomSheet<void>(
  context: ctx,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (d) {
    final id = r['id'], mid = r['memberId'], pay = r['dates'];
    final currency = r['month']['currency'];
    void close() => Navigator.pop(d);
    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                r['name'],
                style: Theme.of(d).textTheme.headlineSmall,
              ),
            ),
            const CloseButton(),
          ],
        ),
        if (c.manager)
          OutlinedButton.icon(
            icon: const Icon(Icons.tune),
            label: Text(d.tr('Salary and work policy')),
            onPressed: () async {
              close();
              if (await editRule(ctx, c.repo, c.ws, [mid], c.state.date) ==
                  true) {
                await c.load();
              }
            },
          ),
        if (pay != null) ...[
          Text(
            '${pay["start"]} — ${pay["end"]}  •  ${d.tr("Payday")} ${pay["payday"]}',
          ),
          for (final k in [
            'earned',
            'projected',
            'basePayMonth',
            'overtimePayMonth',
            'bonusesMonth',
            'advancesMonth',
            'penaltiesMonth',
            'absenceDeductionMonth',
            'lateDeductionMonth',
            'netPayMonth',
            'paid',
          ])
            ListTile(
              dense: true,
              title: Text(d.tr(k)),
              trailing: Text('${cash(r[k])} $currency'),
            ),
          OutlinedButton.icon(
            icon: const Icon(Icons.picture_as_pdf),
            label: Text(d.tr('Payslip PDF')),
            onPressed: () => periodSlip(d, c, r),
          ),
          if (c.manager && id == null && (r['issues'] as List).isEmpty)
            FilledButton(
              onPressed: () {
                close();
                approveBook(ctx, c, [mid]);
              },
              child: Text(d.tr('Approve')),
            ),
          if (id != null) ...paymentActions(ctx, c, r, close),
          dayList(d, c, r, close),
          if (id != null)
            for (final e in payRows(r['history']))
              ListTile(
                title: Text(d.tr(e['kind'])),
                subtitle: Text(
                  '${e["createdAt"].toString().substring(0, 10)} • ${e["data"]["amount"] ?? e["data"]["message"] ?? ""} ${e["data"]["method"] ?? ""} ${e["data"]["note"] ?? ""}',
                ),
              ),
        ],
      ],
    );
  },
);

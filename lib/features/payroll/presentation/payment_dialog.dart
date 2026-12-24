import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/salary_expenses/domain/budget_math.dart';
import 'package:uuid/uuid.dart';

import 'book_cubit.dart';
import 'transfer_fields.dart';

Future<void> paymentDialog(
  BuildContext ctx,
  BookCubit c,
  PayData r,
  String kind,
) async {
  final payment = kind == 'payment', note = ['reply', 'appeal'].contains(kind);
  final key = const Uuid().v4();
  final outstanding = (r['netPayMonth'] - r['paid']) as num;
  var method = 'cash', amount = cash(outstanding), message = '', busy = false;
  String? error;
  await showDialog<void>(
    context: ctx,
    builder: (d) => StatefulBuilder(
      builder: (d, set) {
        Future<void> submit() async {
          final n = parseMoney(amount);
          if (payment && (n == null || n > outstanding + .001) ||
              note && message.trim().isEmpty) {
            return set(() => error = 'Invalid value');
          }
          set(() => busy = true);
          final ok = await c.save('${r["id"]}/$kind', {
            if (payment) ...{
              'amount': n,
              'method': method,
              'note': message,
              'requestId': key,
            },
            if (note) 'message': message,
          });
          if (!d.mounted) return;
          if (ok) {
            Navigator.pop(d);
          } else {
            set(() {
              busy = false;
              error = c.state.error;
            });
          }
        }

        return PopScope(
          canPop: !busy,
          child: AlertDialog(
            scrollable: true,
            title: Text(d.tr(kind)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('${r["name"]} • ${r["dates"]["payday"]}'),
                if (payment)
                  ...transferFields(
                    d,
                    amount,
                    method,
                    busy,
                    (v) => amount = v,
                    (v) => set(() => method = v),
                  ),
                if (note || payment)
                  TextFormField(
                    enabled: !busy,
                    maxLength: payment ? 150 : 500,
                    decoration: InputDecoration(
                      labelText: d.tr('Reference or note'),
                    ),
                    onChanged: (v) => message = v,
                  )
                else
                  Text('${d.tr("Disbursed")} ${cash(r["paid"])}'),
                if (error != null) Text(d.tr(error!)),
              ],
            ),
            actions: [
              TextButton(
                onPressed: busy ? null : () => Navigator.pop(d),
                child: Text(d.tr('Cancel')),
              ),
              FilledButton(
                onPressed: busy ? null : submit,
                child: Text(d.tr('Confirm')),
              ),
            ],
          ),
        );
      },
    ),
  );
}

import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import 'book_cubit.dart';
import 'payment_dialog.dart';

List<Widget> paymentActions(
  BuildContext ctx,
  BookCubit c,
  PayData r,
  VoidCallback close,
) {
  final pending = (r['netPayMonth'] - r['paid']) as num;
  Widget action(String kind, String label) => FilledButton.tonal(
    onPressed: () {
      close();
      paymentDialog(ctx, c, r, kind);
    },
    child: Text(ctx.tr(label)),
  );
  return [
    if (c.manager) ...[
      if (pending > .001)
        action('payment', 'Record payment')
      else if (r['status'] != 'Closed')
        action('close', 'Close period'),
      action('reply', 'Reply to appeal'),
    ] else ...[
      if (r['paid'] > 0) action('confirm', 'Confirm disbursement'),
      action('appeal', 'Request pay review'),
    ],
  ];
}

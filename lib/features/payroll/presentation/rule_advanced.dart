import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import 'book_cubit.dart';
import 'rule_fields.dart';

Widget advancedOvertime(BuildContext ctx, PayData r, VoidCallback update) {
  final labels = [
    'Every minute',
    'Every 5 minutes',
    'Every 15 minutes',
    'Every 30 minutes',
    'Every hour',
  ];
  const steps = [1, 5, 15, 30, 60];
  return ExpansionTile(
    maintainState: true,
    tilePadding: EdgeInsets.zero,
    title: Text(ctx.tr('Advanced overtime settings')),
    subtitle: Text(
      ctx.tr('Skip {skip} min per shift · {step}', {
        'skip': '${r["grace"]}',
        'step': ctx.tr(labels[steps.indexOf(r['round'])]),
      }),
    ),
    children: [
      numberField(
        ctx,
        r,
        'grace',
        'Unpaid minutes after each shift',
        update,
        min: 0,
        max: 480,
      ),
      const SizedBox(height: 14),
      pickValue(
        ctx,
        'Pay for complete blocks of time',
        labels[steps.indexOf(r['round'])],
        labels,
        (v) {
          r['round'] = steps[labels.indexOf(v)];
          update();
        },
      ),
    ],
  );
}

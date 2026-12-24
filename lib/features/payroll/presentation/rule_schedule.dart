import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import 'book_cubit.dart';
import 'rule_fields.dart';

List<Widget> scheduleInputs(BuildContext ctx, PayData r, VoidCallback update) {
  final active = (r['weekdays'] as List).cast<int>();
  void set(String k, dynamic v) {
    r[k] = v;
    update();
  }

  Widget choose(String k, String label, List<String> options) =>
      pickValue(ctx, label, r[k], options, (v) => set(k, v));
  return [
    if (r['unit'] == 'monthly')
      numberField(
        ctx,
        r,
        'divisor',
        'Days used to calculate one day of pay',
        update,
        max: 31,
      ),
    Text(ctx.tr('Working weekdays')),
    Wrap(
      spacing: 5,
      children: [
        for (final i in [6, 0, 1, 2, 3, 4, 5])
          FilterChip(
            label: Text(MaterialLocalizations.of(ctx).narrowWeekdays[i]),
            selected: active.contains(i),
            onSelected: (v) {
              if (v) {
                active.add(i);
              } else if (active.length > 1) {
                active.remove(i);
              }
              update();
            },
          ),
      ],
    ),
    choose('cadence', 'How often do you pay?', [
      'daily',
      'weekly',
      'fortnight',
      'monthly',
    ]),
    if (r['cadence'] == 'monthly')
      numberField(ctx, r, 'payday', 'Payday next month (1–31)', update, max: 31)
    else if (r['cadence'] != 'daily')
      dateField(
        ctx,
        'Choose a payday to repeat',
        r['anchor'],
        (v) => set('anchor', v),
      ),
  ];
}

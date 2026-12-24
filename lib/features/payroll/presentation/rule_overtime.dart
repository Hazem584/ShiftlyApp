import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import '../domain/pay_preview.dart';
import '../domain/rate_simulation.dart';
import 'book_cubit.dart';
import 'rule_advanced.dart';
import 'rule_fields.dart';
import 'rule_section.dart';

Widget overtimeSection(BuildContext ctx, PayData r, VoidCallback update) {
  void set(String k, dynamic v) {
    r[k] = v;
    update();
  }

  final factor = r['overtime'] == 'factor';
  const sample = 47;
  return section(ctx, Icons.more_time, 'Overtime pay', [
    pickValue(
      ctx,
      'How do you pay overtime?',
      r['overtime'],
      ['fixed', 'factor', 'none'],
      (v) {
        if (v != r['overtime'] && v != 'none' && r['overtime'] != 'none') {
          r['extra'] = v == 'factor' ? 1.5 : money(simulateRate(r).extra);
        }
        if (r['overtime'] == 'none' && v == 'factor') {
          r['extra'] = 1.5;
        }
        set('overtime', v);
      },
    ),
    if (r['overtime'] != 'none') ...[
      KeyedSubtree(
        key: ValueKey(factor),
        child: numberField(
          ctx,
          r,
          'extra',
          factor ? 'Times the regular hourly rate' : 'Overtime hourly rate',
          update,
          min: 0,
          limit: 100000,
        ),
      ),
      hint(
        ctx,
        ctx.tr('An hour of paid overtime adds {amount}.', {
          'amount': cash(simulateRate(r).extra),
        }),
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(ctx.tr('Review overtime before paying?')),
        subtitle: Text(
          ctx.tr(
            r['manual']
                ? 'Pending hours stay unpaid until you approve them.'
                : 'Approved attendance adds overtime automatically.',
          ),
        ),
        value: r['manual'],
        onChanged: (v) => set('manual', v),
      ),
      advancedOvertime(ctx, r, update),
      hint(
        ctx,
        ctx.tr(
          'For {worked} extra minutes, skip {skip} and pay {paid} minutes. That adds {amount}.',
          {
            'worked': '$sample',
            'skip': '${(r["grace"] as int).clamp(0, sample)}',
            'paid': '${paidExtraMinutes(r, sample)}',
            'amount': cash(extraPay(r, sample)),
          },
        ),
      ),
    ] else
      hint(ctx, ctx.tr('Time after the shift adds no pay.')),
  ]);
}

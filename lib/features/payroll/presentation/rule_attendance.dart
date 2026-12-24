import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import '../domain/pay_preview.dart';
import '../domain/rate_simulation.dart';
import 'book_cubit.dart';
import 'rule_fields.dart';
import 'rule_section.dart';

Widget attendanceSection(BuildContext ctx, PayData r, VoidCallback update) {
  final shift = r['minutes'] as int;
  final daily = simulateRate(r).daily;
  final threshold =
      r['unit'] != 'hourly' && ['half', 'threshold'].contains(r['partial']);
  final short = threshold
      ? ((r['threshold'] as int) - 60).clamp(1, shift)
      : shift * 5 ~/ 8;
  Widget toggle(String k, String label, String help) => SwitchListTile(
    contentPadding: EdgeInsets.zero,
    title: Text(ctx.tr(label)),
    subtitle: Text(help),
    value: r[k],
    onChanged: (v) {
      r[k] = v;
      update();
    },
  );
  final rest = r['restFactor'] as num;
  final multiplier = r['unit'] == 'monthly' ? rest - 1 : rest;
  return section(ctx, Icons.event, 'Attendance and leave', [
    if (r['unit'] != 'hourly')
      pickValue(
        ctx,
        'What if they leave early?',
        r['partial'],
        ['actual', 'half', 'threshold', 'full'],
        (v) {
          r['partial'] = v;
          r['threshold'] = (r['threshold'] as int).clamp(1, shift);
          update();
        },
      ),
    if (threshold)
      numberField(
        ctx,
        r,
        'threshold',
        'Hours needed for full pay',
        update,
        hours: true,
        max: shift,
      ),
    hint(
      ctx,
      ctx.tr(
        'Working {time} of {shift} hours pays {amount} before any lateness penalty.',
        {
          'time': cash(short / 60),
          'shift': cash(shift / 60),
          'amount': cash(ordinaryPay(r, short)),
        },
      ),
    ),
    toggle(
      'paidBreak',
      'Do breaks count as paid time?',
      ctx.tr('With a 30 minute break, {minutes} minutes count.', {
        'minutes': '${r["paidBreak"] ? shift : (shift - 30).clamp(0, shift)}',
      }),
    ),
    toggle(
      'paidLeave',
      'Pay for approved leave?',
      ctx.tr('One approved workday off is worth {amount}.', {
        'amount': cash(r['paidLeave'] ? daily : 0),
      }),
    ),
    numberField(
      ctx,
      r,
      'restFactor',
      'Rest day pay multiplier (1–10)',
      update,
      min: 1,
      limit: 10,
    ),
    hint(
      ctx,
      ctx.tr(
        r['unit'] == 'monthly'
            ? 'A full rest day adds {amount} to fixed monthly pay.'
            : '1 means normal pay, 2 means double. A full rest day pays {amount}.',
        {'amount': cash(daily * multiplier)},
      ),
    ),
  ]);
}

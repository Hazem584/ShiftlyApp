import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import '../domain/pay_preview.dart';
import 'book_cubit.dart';
import 'rule_fields.dart';
import 'rule_section.dart';

Widget previewSection(
  BuildContext ctx,
  PayData r,
  PayData s,
  VoidCallback update,
) {
  final result = previewPay(r, s);
  final shift = r['minutes'] as int;
  final overtime = r['overtime'] != 'none' && s['worked'] == shift;
  Widget line(String label, num n, {bool bold = false}) => Row(
    children: [
      Expanded(child: Text(ctx.tr(label))),
      Text(cash(n), style: bold ? Theme.of(ctx).textTheme.titleLarge : null),
    ],
  );
  return section(ctx, Icons.calculate_outlined, 'Try a sample month', [
    hint(
      ctx,
      ctx.tr(
        'These sample figures are not saved. Use paid hours, excluding unpaid breaks.',
      ),
    ),
    numberField(ctx, s, 'days', 'Workdays this month', () {
      s['extraDays'] = (s['extraDays'] as int).clamp(0, s['days']);
      update();
    }, max: 31),
    KeyedSubtree(
      key: ValueKey(shift),
      child: numberField(
        ctx,
        s,
        'worked',
        'Regular hours per day',
        update,
        hours: true,
        max: shift,
      ),
    ),
    if (overtime) ...[
      KeyedSubtree(
        key: ValueKey(('days', s['days'])),
        child: numberField(
          ctx,
          s,
          'extraDays',
          'Days with overtime',
          update,
          min: 0,
          max: s['days'],
        ),
      ),
      numberField(
        ctx,
        s,
        'extraMinutes',
        'Extra minutes on each of those days',
        update,
        min: 0,
        max: 1440,
      ),
      hint(
        ctx,
        ctx.tr('Assuming approval, {minutes} overtime minutes will be paid.', {
          'minutes': '${result.minutes}',
        }),
      ),
    ] else if (r['overtime'] != 'none')
      hint(ctx, ctx.tr('Overtime starts after a full shift.')),
    numberField(
      ctx,
      s,
      'deduct',
      'Other deductions this month',
      update,
      min: 0,
    ),
    if (r['unit'] == 'monthly')
      hint(
        ctx,
        ctx.tr(
          'The monthly salary is fixed. Enter any absence deductions above.',
        ),
      ),
    line('Full base pay', result.base),
    line('Overtime pay', result.extra),
    line('Short shift deductions', result.shortfall),
    line('Other deductions this month', s['deduct']),
    const Divider(height: 1),
    line('Estimated take-home pay', result.net, bold: true),
  ], highlight: true);
}

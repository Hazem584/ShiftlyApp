import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import '../domain/rate_simulation.dart';
import 'book_cubit.dart';
import 'rule_fields.dart';
import 'rule_schedule.dart';

List<Widget> ruleOptions(BuildContext ctx, PayData r, VoidCallback update) {
  void set(String k, dynamic v) {
    r[k] = v;
    update();
  }

  Widget choose(String k, String label, List<String> options) =>
      pickValue(ctx, label, r[k], options, (v) => set(k, v));
  Widget toggle(String k, String label) => SwitchListTile(
    contentPadding: EdgeInsets.zero,
    title: Text(ctx.tr(label)),
    value: r[k],
    onChanged: (v) => set(k, v),
  );
  final sim = simulateRate(r);
  return [
    choose('unit', 'Wage basis', ['monthly', 'weekly', 'daily', 'hourly']),
    numberField(ctx, r, 'rate', 'Contract amount', update),
    numberField(ctx, r, 'minutes', 'Standard shift minutes', update, max: 1440),
    ...scheduleInputs(ctx, r, update),
    choose('overtime', 'Overtime method', ['fixed', 'factor', 'none']),
    if (r['overtime'] != 'none') ...[
      numberField(
        ctx,
        r,
        'extra',
        r['overtime'] == 'factor'
            ? 'Overtime multiplier'
            : 'Overtime hourly rate',
        update,
        min: 0,
      ),
      numberField(
        ctx,
        r,
        'grace',
        'Overtime grace minutes',
        update,
        min: 0,
        max: 480,
      ),
      pickValue(ctx, 'Round down to minutes', r['round'].toString(), [
        '1',
        '5',
        '15',
        '30',
        '60',
      ], (v) => set('round', int.parse(v))),
      toggle('manual', 'Require overtime approval'),
    ],
    numberField(ctx, r, 'restFactor', 'Rest day multiplier', update),
    toggle('paidBreak', 'Include paid breaks'),
    toggle('paidLeave', 'Pay approved leave'),
    if (r['unit'] != 'hourly')
      choose('partial', 'Short shift policy', [
        'actual',
        'half',
        'threshold',
        'full',
      ]),
    if (['half', 'threshold'].contains(r['partial']))
      numberField(
        ctx,
        r,
        'threshold',
        'Full day threshold in minutes',
        update,
        max: 1440,
      ),
    Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          '${ctx.tr("Daily rate")}  ${cash(sim.daily)}   •   ${ctx.tr("Hourly rate")}  ${sim.hourly.toStringAsFixed(3)}\n${ctx.tr("Overtime hourly rate")}  ${cash(sim.extra)}\n${ctx.tr("26 / 30 workdays")}   ${cash(sim.daily * 26)} / ${cash(sim.daily * 30)}',
        ),
      ),
    ),
  ];
}

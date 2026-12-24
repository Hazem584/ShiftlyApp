import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import '../domain/rate_simulation.dart';
import 'book_cubit.dart';
import 'rule_attendance.dart';
import 'rule_fields.dart';
import 'rule_overtime.dart';
import 'rule_preview.dart';
import 'rule_schedule.dart';
import 'rule_section.dart';

List<Widget> ruleOptions(
  BuildContext ctx,
  PayData r,
  PayData sample,
  VoidCallback update,
) {
  final rates = simulateRate(r);
  return [
    section(ctx, Icons.payments_outlined, 'Basic pay and payday', [
      pickValue(
        ctx,
        'How is pay calculated?',
        r['unit'],
        ['monthly', 'weekly', 'daily', 'hourly'],
        (v) {
          r['unit'] = v;
          update();
        },
      ),
      numberField(ctx, r, 'rate', switch (r['unit']) {
        'monthly' => 'Pay per month',
        'weekly' => 'Pay per week',
        'daily' => 'Pay per day',
        _ => 'Pay per hour',
      }, update),
      numberField(
        ctx,
        r,
        'minutes',
        'Shift length in hours',
        () {
          sample['worked'] = r['minutes'];
          update();
        },
        hours: true,
        max: 1440,
      ),
      hint(
        ctx,
        ctx.tr('A full shift pays {day}. One hour is worth {hour}.', {
          'day': cash(rates.daily),
          'hour': rates.hourly.toStringAsFixed(3),
        }),
      ),
      ...scheduleInputs(ctx, r, update),
    ]),
    overtimeSection(ctx, r, update),
    attendanceSection(ctx, r, update),
    Form(child: previewSection(ctx, r, sample, update)),
  ];
}

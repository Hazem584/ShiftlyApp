import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import '../../domain/budget_info.dart';
import '../../domain/budget_math.dart';

typedef GoalFieldSpec = ({
  String key,
  String label,
  String hint,
  String? helper,
  bool numeric,
});

const goalFieldSpecs = <GoalFieldSpec>[
  (
    key: 'title',
    label: 'Goal name',
    hint: 'e.g. Emergency fund, New phone',
    helper: null,
    numeric: false,
  ),
  (
    key: 'target',
    label: 'Target amount',
    hint: '10000',
    helper: 'Total amount you want to reach',
    numeric: true,
  ),
  (
    key: 'initial',
    label: 'Already saved so far',
    hint: '0',
    helper: 'Money you already have for this goal (0 if starting fresh)',
    numeric: true,
  ),
  (
    key: 'monthly',
    label: 'Monthly saving plan',
    hint: '1000',
    helper: 'How much you plan to save each month to estimate time left',
    numeric: true,
  ),
];

Widget buildGoalFormField(
  BuildContext ctx,
  GoalFieldSpec f,
  Json? existing,
  String currency,
  bool busy,
  Map<String, dynamic> data,
) => TextFormField(
  initialValue: existing?[f.key]?.toString() ?? (f.key == 'initial' ? '0' : ''),
  enabled: !busy,
  keyboardType: f.numeric
      ? const TextInputType.numberWithOptions(decimal: true)
      : TextInputType.text,
  decoration: InputDecoration(
    labelText: ctx.tr(f.label),
    hintText: ctx.tr(f.hint),
    helperText: f.helper == null ? null : ctx.tr(f.helper!),
    helperMaxLines: 2,
    suffixText: f.numeric ? currency : null,
  ),
  validator: (v) {
    final t = v!.trim();
    final val = f.numeric ? parseMoney(t, zero: f.key == 'initial') : t;
    data[f.key] = val;
    return t.isEmpty || t.length > 120 || val == null
        ? ctx.tr('Invalid value')
        : null;
  },
);

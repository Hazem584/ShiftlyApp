import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import 'rule_fields.dart';

List<Widget> transferFields(
  BuildContext d,
  String amount,
  String method,
  bool busy,
  ValueChanged<String> onAmount,
  ValueChanged<String> onMethod,
) => [
  TextFormField(
    initialValue: amount,
    enabled: !busy,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    onChanged: onAmount,
    decoration: InputDecoration(labelText: d.tr('Amount')),
  ),
  pickValue(d, 'Payment method', method, [
    'cash',
    'bank',
    'instapay',
    'wallet',
    'other',
  ], onMethod),
];

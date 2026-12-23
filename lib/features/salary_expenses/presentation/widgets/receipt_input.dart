import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

Widget receiptInput(
  BuildContext ctx,
  String name,
  String value,
  bool busy,
  ValueChanged<String> change, {
  int version = 0,
}) => TextFormField(
  key: ValueKey((name, version)),
  initialValue: value,
  enabled: !busy,
  onChanged: change,
  keyboardType: const TextInputType.numberWithOptions(decimal: true),
  decoration: InputDecoration(labelText: ctx.tr(name)),
);

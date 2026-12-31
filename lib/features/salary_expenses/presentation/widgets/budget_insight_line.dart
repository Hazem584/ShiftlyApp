import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

Widget budgetInsightLine(
  BuildContext context,
  String label,
  String value, {
  bool localized = false,
}) => Padding(
  padding: const EdgeInsets.symmetric(vertical: 4),
  child: Row(
    children: [
      Expanded(child: Text(localized ? label : context.tr(label))),
      const SizedBox(width: 12),
      Flexible(
        child: Text(
          value,
          textAlign: TextAlign.end,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
    ],
  ),
);

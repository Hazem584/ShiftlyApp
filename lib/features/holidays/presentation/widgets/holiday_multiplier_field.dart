import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/holidays/domain/holiday_models.dart';

Widget holidayMultiplierField(
  BuildContext context,
  HolidayPolicyModel policy,
  bool busy,
  ValueChanged<HolidayPolicyModel> onChanged,
) => DropdownButtonFormField<double>(
  initialValue:
      const [1.0, 1.5, 2.0, 3.0].contains(policy.holidayWorkMultiplier)
      ? policy.holidayWorkMultiplier
      : 2.0,
  isExpanded: true,
  decoration: InputDecoration(
    labelText: context.tr('Pay multiplier when worked'),
  ),
  items: [
    DropdownMenuItem(value: 1.0, child: Text(context.tr('1x (Normal day)'))),
    DropdownMenuItem(
      value: 1.5,
      child: Text(context.tr('1.5x (Time and a half)')),
    ),
    DropdownMenuItem(value: 2.0, child: Text(context.tr('2x (Double pay)'))),
    DropdownMenuItem(value: 3.0, child: Text(context.tr('3x (Triple pay)'))),
  ],
  onChanged: busy
      ? null
      : (v) {
          if (v != null) onChanged(policy.copyWith(holidayWorkMultiplier: v));
        },
);

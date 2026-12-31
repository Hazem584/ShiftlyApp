import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import 'employee_formatters.dart';

String shiftDurationStatus(
  BuildContext context,
  DateTime now,
  DateTime end,
  bool isOvertime,
) {
  String duration(Duration value) => shiftDurationLabel(context, value);
  return isOvertime
      ? context.tr('+{time} overtime', {'time': duration(now.difference(end))})
      : context.tr('{time} left', {
          'time': duration(
            end.difference(now).isNegative
                ? Duration.zero
                : end.difference(now),
          ),
        });
}

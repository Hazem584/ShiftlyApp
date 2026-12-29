import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

String dayLabel(BuildContext ctx, String status) => ctx.tr(switch (status) {
  'present' => 'Present',
  'late' => 'Late',
  'absent' => 'Absent',
  'leave' => 'On leave',
  _ => 'Rest day',
});

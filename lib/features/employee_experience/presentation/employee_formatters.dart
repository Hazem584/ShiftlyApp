import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/utils/workspace_time.dart';

String employeeTime(BuildContext context, DateTime? value, String timezone) =>
    value == null
    ? '—'
    : WorkspaceTime.time(
        value,
        timezone,
        locale: Localizations.localeOf(context).toString(),
      );

String shiftDurationLabel(BuildContext context, Duration value) {
  final minutes = value.inMinutes.abs();
  final args = {'hours': '${minutes ~/ 60}', 'minutes': '${minutes % 60}'};
  return context.tr(minutes >= 60 ? '{hours}h {minutes}m' : '{minutes}m', args);
}

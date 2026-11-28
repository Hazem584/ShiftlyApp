import 'package:flutter/material.dart';
import 'package:shiftly/core/utils/workspace_time.dart';

String employeeTime(BuildContext context, DateTime? value, String timezone) =>
    value == null
    ? '—'
    : WorkspaceTime.time(
        value,
        timezone,
        locale: Localizations.localeOf(context).toString(),
      );

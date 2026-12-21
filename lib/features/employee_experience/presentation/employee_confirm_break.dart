import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/utils/work_duration.dart';
import 'package:shiftly/core/widgets/confirm_action.dart';

Future<bool> confirmBreak(BuildContext context, int seconds, bool arabic) =>
    confirmAction(
      context,
      title: 'Start a break?',
      message: context.tr('Available break: {duration}', {
        'duration': workDuration((seconds / 60).ceil(), arabic: arabic),
      }),
      action: 'Start break',
    );

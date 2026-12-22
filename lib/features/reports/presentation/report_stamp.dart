import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/utils/workspace_time.dart';
import 'package:shiftly/features/reports/domain/attendance_report.dart';

Widget reportStamp(
  BuildContext context,
  AttendanceReport report,
) => DefaultTextStyle(
  style: Theme.of(context).textTheme.bodySmall!
      .copyWith(fontFamilyFallback: const ['Cairo']),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('${report.workspaceName} • ${report.timezone}'),
      Text(
        '${context.tr('Generated at')}: ${WorkspaceTime.dateTime(report.generatedAt, report.timezone, locale: Localizations.localeOf(context).languageCode)}',
      ),
      const SizedBox(height: 12),
    ],
  ),
);

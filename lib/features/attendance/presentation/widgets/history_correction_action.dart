import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/attendance/domain/entities/attendance_record_api.dart';
import 'package:shiftly/features/attendance/domain/entities/attendance_review_status.dart';
import 'package:shiftly/features/team_work/presentation/dialogs/correction_request_dialog.dart';

Widget historyCorrectionAction(
  BuildContext context,
  AttendanceRecordApi record,
  String timezone,
) =>
    record.clockOutAt != null &&
        record.reviewStatus != AttendanceReviewStatus.rejected
    ? IconButton(
        tooltip: context.tr('Request attendance correction'),
        icon: const Icon(Icons.edit_calendar_outlined),
        onPressed: () async {
          final sent = await showCorrectionRequest(
            context,
            record,
            record.workspaceTimezone ?? timezone,
          );
          if (sent == true && context.mounted) {
            context.push('/team-work?tab=corrections');
          }
        },
      )
    : const SizedBox.shrink();

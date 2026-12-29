import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/utils/work_duration.dart';
import 'package:shiftly/core/utils/workspace_time.dart';
import 'package:shiftly/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:shiftly/features/attendance/presentation/widgets/attendance_highlight.dart';
import 'package:shiftly/features/attendance/presentation/widgets/attendance_record_card_details.dart';
import 'package:shiftly/features/attendance/presentation/widgets/synced_offline_badge.dart';

DataRow buildAttendanceRecordsDataRow(
  BuildContext context,
  AttendanceRecordApi record,
  String timezone, {
  VoidCallback? onTap,
  Widget? trailing,
  bool changed = false,
}) {
  final locale = Localizations.localeOf(context).toString();
  String time(DateTime? value) => value == null
      ? '—'
      : WorkspaceTime.time(
          value,
          record.workspaceTimezone ?? timezone,
          locale: locale,
        );
  final (label, color, background) = attendanceReviewStatusStyle(
    context,
    record.reviewStatus,
  );
  return DataRow(
    key: ValueKey(record.id),
    onSelectChanged: onTap == null ? null : (_) => onTap(),
    cells: [
      DataCell(
        AttendanceHighlight(
          record: record,
          changed: changed,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              Text(
                record.employee.displayName,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              if (record.syncedOffline) const SyncedOfflineBadge(),
            ],
          ),
        ),
      ),
      DataCell(Text(time(record.clockInAt))),
      DataCell(Text(time(record.clockOutAt))),
      DataCell(
        Text(
          record.workedMinutes == null
              ? '—'
              : workDuration(
                  record.workedMinutes!,
                  arabic: locale.startsWith('ar'),
                ),
        ),
      ),
      DataCell(
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            context.tr(label),
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ),
      ),
      if (trailing != null) DataCell(trailing),
    ],
  );
}

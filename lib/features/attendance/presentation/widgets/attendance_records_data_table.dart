import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/utils/work_duration.dart';
import 'package:shiftly/core/utils/workspace_time.dart';
import 'package:shiftly/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:shiftly/features/attendance/presentation/widgets/attendance_record_card_details.dart';
import 'package:shiftly/features/attendance/presentation/widgets/synced_offline_badge.dart';
import 'package:shiftly/features/shifts/domain/repositories/shift_repository.dart';

class AttendanceRecordsDataTable extends StatelessWidget {
  const AttendanceRecordsDataTable({
    required this.records,
    required this.timezone,
    this.onTap,
    this.trailing,
    super.key,
  });

  final List<AttendanceRecordApi> records;
  final String timezone;
  final ValueChanged<AttendanceRecordApi>? onTap;
  final Widget Function(AttendanceRecordApi record)? trailing;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    return Card(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          showCheckboxColumn: false,
          columns: [
            DataColumn(label: Text(context.tr('Employee'))),
            DataColumn(label: Text(context.tr('Clock in'))),
            DataColumn(label: Text(context.tr('Clock out'))),
            DataColumn(label: Text(context.tr('Worked'))),
            DataColumn(label: Text(context.tr('Status'))),
            if (trailing != null) DataColumn(label: Text(context.tr('Actions'))),
          ],
          rows: [
            for (final r in records) ...[
              DataRow(
                onSelectChanged: onTap == null ? null : (_) => onTap!(r),
                cells: [
                  DataCell(Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(r.employee.displayName, style: const TextStyle(fontWeight: FontWeight.w600)),
                      if (r.syncedOffline) ...[const SizedBox(width: 8), const SyncedOfflineBadge()],
                    ],
                  )),
                  DataCell(Text(WorkspaceTime.time(r.clockInAt, r.workspaceTimezone ?? timezone, locale: locale))),
                  DataCell(Text(r.clockOutAt == null ? '—' : WorkspaceTime.time(r.clockOutAt, r.workspaceTimezone ?? timezone, locale: locale))),
                  DataCell(Text(r.workedMinutes != null ? workDuration(r.workedMinutes!, arabic: locale.startsWith('ar')) : '—')),
                  DataCell(_statusChip(context, r.reviewStatus)),
                  if (trailing != null) DataCell(trailing!(r)),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _statusChip(BuildContext context, AttendanceReviewStatus status) {
    final (label, color, bg) = attendanceReviewStatusStyle(context, status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
      child: Text(context.tr(label), style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12)),
    );
  }
}

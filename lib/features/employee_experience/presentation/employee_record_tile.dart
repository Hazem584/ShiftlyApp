import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/utils/work_duration.dart';
import 'package:shiftly/core/utils/workspace_time.dart';
import 'package:shiftly/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:shiftly/features/attendance/domain/services/payable_overtime.dart';
import 'package:shiftly/features/attendance/presentation/widgets/attendance_record_card_details.dart';

import 'employee_record_screen.dart';
import 'employee_shift_card.dart';

class EmployeeRecordTile extends StatelessWidget {
  const EmployeeRecordTile({
    required this.record,
    required this.timezone,
    this.trailing,
    super.key,
  });
  final AttendanceRecordApi record;
  final String timezone;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) {
    final zone = record.workspaceTimezone ?? timezone;
    final locale = Localizations.localeOf(context).toString();
    final date =
        record.operationalDate ?? WorkspaceTime.dateKey(record.clockInAt, zone);
    final (label, color, background) = attendanceReviewStatusStyle(
      context,
      record.reviewStatus,
    );
    String duration(int minutes) =>
        workDuration(minutes, arabic: locale.startsWith('ar'));
    final extra = payableOvertime(record);
    final details = [
      if (record.clockOutAt != null)
        duration(record.netWorkedMinutes ?? record.workedMinutes ?? 0),
      if (record.clockOutAt != null && extra > 0)
        context.tr('Overtime: {time}', {'time': duration(extra)}),
      if (record.minutesLate > 0)
        context.tr('Late by {minutes} minutes', {
          'minutes': record.minutesLate.toString(),
        }),
    ];
    return EmployeeShiftCard(
      trailing: trailing,
      date: DateFormat.yMMMEd(locale)
          .format(DateTime.parse(date.split('T').first)),
      title: record.templateName ?? context.tr('Scheduled shift'),
      hours:
          '${WorkspaceTime.time(record.clockInAt, zone, locale: locale)}–${WorkspaceTime.time(record.clockOutAt, zone, locale: locale)}',
      label: context.tr(label),
      statusColor: color,
      statusSurface: background,
      detail: details.isEmpty ? null : details.join('  ·  '),
      icon: record.minutesLate > 0
          ? Icons.schedule_outlined
          : Icons.event_available_outlined,
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => EmployeeRecordScreen(record: record, timezone: zone),
        ),
      ),
    );
  }
}

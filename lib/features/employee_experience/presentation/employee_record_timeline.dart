import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/utils/workspace_time.dart';
import 'package:shiftly/core/widgets/surface_card.dart';
import 'package:shiftly/features/attendance/domain/entities/attendance_record_api.dart';

class EmployeeRecordTimeline extends StatelessWidget {
  const EmployeeRecordTimeline({
    super.key,
    required this.record,
    required this.zone,
  });
  final AttendanceRecordApi record;
  final String zone;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final usedBreak = ((record.breakState?.consumedSeconds ?? 0) / 60).round();
    final steps = [
      (
        Icons.login_rounded,
        const Color(0xFF10B981),
        'Clocked in',
        WorkspaceTime.time(record.clockInAt, zone),
      ),
      if (usedBreak > 0)
        (
          Icons.coffee_outlined,
          const Color(0xFFF59E0B),
          'Break',
          '$usedBreak ${context.tr('min')}',
        ),
      if (record.scheduledEndAt != null)
        (
          Icons.schedule_outlined,
          colors.onSurfaceVariant,
          'Scheduled end',
          WorkspaceTime.time(record.scheduledEndAt, zone),
        ),
      (
        Icons.logout_rounded,
        record.clockOutAt != null ? colors.primary : const Color(0xFF10B981),
        'Clocked out',
        record.clockOutAt != null
            ? WorkspaceTime.time(record.clockOutAt, zone)
            : context.tr('Active'),
      ),
    ];
    return SurfaceCard(
      key: const Key('employee-record-timeline'),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          for (var i = 0; i < steps.length; i++)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  children: [
                    Icon(steps[i].$1, size: 20, color: steps[i].$2),
                    if (i < steps.length - 1)
                      Container(
                        width: 2,
                        height: 22,
                        margin: const EdgeInsets.symmetric(vertical: 2),
                        color: colors.outlineVariant,
                      ),
                  ],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            context.tr(steps[i].$3),
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                        Text(
                          steps[i].$4,
                          style: TextStyle(color: colors.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

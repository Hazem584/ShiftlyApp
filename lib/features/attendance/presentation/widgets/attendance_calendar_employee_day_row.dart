import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/theme/app_theme.dart';
import 'package:shiftly/features/attendance/domain/repositories/attendance_calendar_repository.dart';
import 'package:shiftly/features/attendance/presentation/widgets/attendance_calendar_day_row_details.dart';
import 'package:shiftly/features/attendance/presentation/widgets/attendance_calendar_legend.dart';

class AttendanceCalendarEmployeeDayRow extends StatelessWidget {
  const AttendanceCalendarEmployeeDayRow({
    super.key,
    required this.entry,
    required this.timezone,
  });

  final AttendanceCalendarEntry entry;
  final String timezone;

  @override
  Widget build(BuildContext context) {
    final name = entry.employee.displayName;
    final initials = calendarEmployeeInitials(name);
    final details = calendarEmployeeDayDetails(context, entry, timezone);
    final avatarUrl = entry.employee.avatarUrl;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            foregroundImage: avatarUrl == null
                ? null
                : ResizeImage.resizeIfNeeded(96, 96, NetworkImage(avatarUrl)),
            onForegroundImageError: avatarUrl == null ? null : (_, _) {},
            child: Text(initials.isEmpty ? '?' : initials),
          ),
          const SizedBox(width: AppSpacing.s),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, maxLines: 2, overflow: TextOverflow.ellipsis),
                if (details.isNotEmpty)
                  Text(
                    details.join(' • '),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              context.tr(calendarStatusLabel(entry.status)),
              style: TextStyle(
                color: calendarStatusColor(entry.status),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

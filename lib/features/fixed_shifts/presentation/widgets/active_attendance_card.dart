import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/utils/workspace_time.dart';
import 'package:shiftly/core/widgets/slide_action_button.dart';
import 'package:shiftly/core/widgets/surface_card.dart';
import 'package:shiftly/features/employee_experience/presentation/shift_progress_bar.dart';
import 'package:shiftly/features/fixed_shifts/domain/repositories/fixed_shift_repository.dart';
import 'package:shiftly/features/fixed_shifts/presentation/widgets/active_attendance_header.dart';

class ActiveAttendanceCard extends StatelessWidget {
  const ActiveAttendanceCard({
    super.key,
    required this.attendance,
    required this.timezone,
    required this.busy,
    required this.onClockOut,
  });

  final FlexibleAttendance attendance;
  final String timezone;
  final bool busy;
  final VoidCallback onClockOut;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final tz = attendance.workspaceTimezone ?? timezone;
    final locale = Localizations.localeOf(context).toString();
    return SurfaceCard(
      child: StreamBuilder<int>(
        stream: Stream<int>.periodic(const Duration(seconds: 30), (v) => v),
        builder: (_, _) {
          final now = DateTime.now().toUtc();
          final isOt =
              attendance.scheduledEndAt != null &&
              now.isAfter(attendance.scheduledEndAt!);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ActiveAttendanceHeader(attendance: attendance, isOvertime: isOt),
              const SizedBox(height: 12),
              Text(
                context.tr('Clocked in: {time}', {
                  'time': WorkspaceTime.dateTime(
                    attendance.clockInAt,
                    tz,
                    locale: locale,
                  ),
                }),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              if (attendance.minutesLate > 0)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    context.tr('{minutes} min late', {
                      'minutes': '${attendance.minutesLate}',
                    }),
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: const Color(0xFFF59E0B),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              ShiftProgressBar(
                scheduledStartAt: attendance.scheduledStartAt,
                scheduledEndAt: attendance.scheduledEndAt,
                now: now,
                isOpen: true,
                timezone: tz,
              ),
              const SizedBox(height: 14),
              SlideActionButton(
                label: context.tr('Clock out'),
                icon: Icons.logout_rounded,
                busy: busy,
                allowTap: false,
                accentColor: isOt ? const Color(0xFFF59E0B) : colors.primary,
                onConfirmed: onClockOut,
              ),
            ],
          );
        },
      ),
    );
  }
}

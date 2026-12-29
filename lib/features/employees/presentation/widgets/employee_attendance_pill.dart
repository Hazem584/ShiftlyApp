import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/models/employee.dart';
import 'package:shiftly/core/widgets/motion_helpers.dart';

class EmployeeAttendancePill extends StatelessWidget {
  const EmployeeAttendancePill({super.key, required this.employee});

  final Employee employee;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final (
      label,
      icon,
      tone,
    ) = employee.employmentStatus == EmploymentStatus.active
        ? employee.today?.paused == true
              ? ('On break', Icons.coffee, colors.primary)
              : employee.today?.status == 'ON_LEAVE'
              ? ('On leave', Icons.beach_access, colors.primary)
              : switch (employee.attendanceStatus) {
                  AttendanceStatus.present => (
                    employee.today?.status == 'PRESENT'
                        ? 'Shift finished'
                        : 'On shift',
                    Icons.check_circle_outline_rounded,
                    colors.brightness == Brightness.dark
                        ? const Color(0xFF6EE7B7)
                        : const Color(0xFF086249),
                  ),
                  AttendanceStatus.late => (
                    'Late',
                    Icons.schedule_rounded,
                    colors.brightness == Brightness.dark
                        ? const Color(0xFFFFCC83)
                        : const Color(0xFF864000),
                  ),
                  AttendanceStatus.absent => (
                    'Absent',
                    Icons.person_off_outlined,
                    colors.error,
                  ),
                  _ => (
                    'Not started',
                    Icons.radio_button_unchecked_rounded,
                    colors.onSurfaceVariant,
                  ),
                }
        : (
            'Inactive',
            Icons.pause_circle_outline_rounded,
            colors.onSurfaceVariant,
          );

    return AnimatedContainer(
      duration: motionDuration(context, 260),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: AnimatedSize(
        duration: motionDuration(context, 220),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: tone),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                context.tr(label),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: tone,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

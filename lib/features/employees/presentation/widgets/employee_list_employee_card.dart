import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/models/employee.dart';

class EmployeeListEmployeeCard extends StatelessWidget {
  const EmployeeListEmployeeCard({super.key, required this.employee});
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
        ? switch (employee.attendanceStatus) {
            AttendanceStatus.present => (
              'On shift',
              Icons.check_circle_outline_rounded,
              const Color(0xFF34D399),
            ),
            AttendanceStatus.late => (
              'Late',
              Icons.schedule_rounded,
              const Color(0xFFF59E0B),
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

    return Card(
      child: MergeSemantics(
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 8,
          ),
          leading: CircleAvatar(
            radius: 22,
            backgroundColor: colors.primaryContainer,
            foregroundColor: colors.primary,
            child: Text(employee.initials),
          ),
          title: Text(employee.displayName, style: theme.textTheme.titleMedium),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(employee.displayJobTitle),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: tone.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 12, color: tone),
                    const SizedBox(width: 4),
                    Text(
                      context.tr(label),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: tone,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          trailing: Icon(
            Icons.chevron_right_rounded,
            color: colors.onSurfaceVariant,
          ),
          onTap: () => context.push('/employees/${employee.id}'),
        ),
      ),
    );
  }
}

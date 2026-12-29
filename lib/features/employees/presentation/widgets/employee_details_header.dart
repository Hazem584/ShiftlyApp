import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/models/employee.dart';
import 'package:shiftly/core/theme/app_palette.dart';
import 'package:shiftly/core/widgets/surface_card.dart';
import 'package:shiftly/features/employees/presentation/widgets/employee_attendance_pill.dart';
import 'package:shiftly/features/employees/presentation/widgets/employee_status_badge.dart';

class EmployeeDetailsHeader extends StatelessWidget {
  const EmployeeDetailsHeader({
    super.key,
    required this.employee,
    this.onAssignTask,
  });

  final Employee employee;
  final VoidCallback? onAssignTask;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final theme = Theme.of(context);
    final avatar = employee.avatarUrl?.trim();
    final hasAvatar = avatar != null && avatar.isNotEmpty;
    return SurfaceCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Hero(
            tag: 'employee-avatar-${employee.id}',
            child: CircleAvatar(
              radius: 30,
              backgroundColor: palette.field,
              foregroundColor: palette.ink,
              foregroundImage: hasAvatar ? NetworkImage(avatar) : null,
              child: Text(employee.initials, style: theme.textTheme.titleLarge),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  employee.displayName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 2),
                Text(
                  employee.displayJobTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: palette.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    if (employee.startDate != null)
                      Text(
                        context.tr('Joined {date}', {
                          'date': MaterialLocalizations.of(context)
                              .formatShortDate(employee.startDate!),
                        }),
                      ),
                    EmployeeStatusBadge(status: employee.employmentStatus),
                    EmployeeAttendancePill(employee: employee),
                  ],
                ),
              ],
            ),
          ),
          if (onAssignTask != null) ...[
            const SizedBox(width: 8),
            IconButton.filledTonal(
              key: const Key('employee-profile-assign-task'),
              tooltip: context.tr('Assign task'),
              onPressed: onAssignTask,
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              icon: const Icon(Icons.assignment_add),
            ),
          ],
        ],
      ),
    );
  }
}

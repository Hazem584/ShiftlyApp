import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shiftly/core/models/employee.dart';
import 'package:shiftly/core/widgets/animated_press_scale.dart';
import 'package:shiftly/features/employees/presentation/widgets/employee_attendance_pill.dart';

class EmployeeListEmployeeCard extends StatelessWidget {
  const EmployeeListEmployeeCard({super.key, required this.employee});
  final Employee employee;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return AnimatedPressScale(
      pressedScale: 0.985,
      child: Card(
        child: MergeSemantics(
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            leading: Hero(
              tag: 'employee-avatar-${employee.id}',
              child: CircleAvatar(
                radius: 22,
                backgroundColor: colors.primaryContainer,
                foregroundColor: colors.primary,
                child: Text(employee.initials),
              ),
            ),
            title: Text(
              employee.displayName,
              style: theme.textTheme.titleMedium,
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(employee.displayJobTitle),
                const SizedBox(height: 6),
                EmployeeAttendancePill(employee: employee),
              ],
            ),
            trailing: Icon(
              Icons.chevron_right_rounded,
              color: colors.onSurfaceVariant,
            ),
            onTap: () => context.push('/employees/${employee.id}'),
          ),
        ),
      ),
    );
  }
}

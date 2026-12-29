import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shiftly/core/models/employee.dart';
import 'package:shiftly/core/widgets/animated_press_scale.dart';
import 'package:shiftly/features/employees/presentation/widgets/employee_attendance_pill.dart';

import 'live_shift.dart';
import 'team_actions.dart';

class EmployeeListEmployeeCard extends StatelessWidget {
  const EmployeeListEmployeeCard({super.key, required this.employee});
  final Employee employee;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Dismissible(
      key: ValueKey(employee.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: AlignmentDirectional.centerEnd,
        color: colors.primaryContainer,
        padding: const EdgeInsets.all(20),
        child: const Icon(Icons.person),
      ),
      confirmDismiss: (_) async {
        context.push('/employees/${employee.id}');
        return false;
      },
      child: AnimatedPressScale(
        pressedScale: 0.985,
        child: Card(
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
              leading: Hero(
                tag: 'employee-avatar-${employee.id}',
                child: CircleAvatar(
                  radius: 22,
                  foregroundImage: employee.avatarUrl?.isNotEmpty == true
                      ? NetworkImage(employee.avatarUrl!)
                      : null,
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
                  LiveShift(employee),
                ],
              ),
              trailing: quickActions(context, employee),
              onTap: () => context.push('/employees/${employee.id}'),
            ),
          ),
        ),
      ),
    );
  }
}

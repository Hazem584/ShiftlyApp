import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/models/employee.dart';
import 'package:shiftly/core/widgets/animated_press_scale.dart';
import 'package:shiftly/features/employees/presentation/widgets/employee_attendance_pill.dart';
import 'package:shiftly/features/team_work/domain/team_work_repository.dart';
import 'package:shiftly/features/team_work/presentation/dialogs/assign_team_task_dialog.dart';

import '../cubit/employees_cubit.dart';
import 'employee_avatar.dart';
import 'live_shift.dart';
import 'team_actions.dart';

class EmployeeListEmployeeCard extends StatelessWidget {
  const EmployeeListEmployeeCard({super.key, required this.employee});
  final Employee employee;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final ws = context.read<EmployeesCubit?>()?.currentScope?.workspaceId;
    final task =
        ws != null &&
        getIt.isRegistered<TeamWorkRepository>() &&
        employee.employmentStatus == EmploymentStatus.active;
    return Dismissible(
      key: ValueKey(employee.id),
      direction: task
          ? DismissDirection.horizontal
          : DismissDirection.endToStart,
      background: Container(
        color: colors.secondaryContainer,
        alignment: AlignmentDirectional.centerStart,
        padding: const EdgeInsets.all(16),
        child: Text(context.tr(task ? "Assign task" : "Overview")),
      ),
      secondaryBackground: Container(
        alignment: AlignmentDirectional.centerEnd,
        color: colors.primaryContainer,
        padding: const EdgeInsets.all(20),
        child: const Icon(Icons.person),
      ),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd && task) {
          await showAssignTeamTaskDialog(
            context,
            workspaceId: ws,
            initial: [employee],
          );
          return false;
        }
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
              leading: employeeAvatar(context, employee),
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

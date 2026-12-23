import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/session/session_coordinator.dart';
import 'package:shiftly/features/attendance/domain/repositories/attendance_controls_repository.dart';
import 'package:shiftly/features/attendance/presentation/refresh_attendance_views.dart';
import 'package:shiftly/features/auth/domain/entities/current_user.dart';
import 'package:shiftly/features/employees/domain/repositories/employee_repository.dart';
import 'package:shiftly/features/team_work/domain/team_work_repository.dart';

import 'calendar_day_employee_action_dialog.dart';

class AttendanceCalendarDayManagerButton extends StatelessWidget {
  const AttendanceCalendarDayManagerButton({
    required this.date,
    required this.timezone,
    super.key,
  });

  final DateTime date;
  final String timezone;

  @override
  Widget build(BuildContext context) {
    final membership = context
        .watch<SessionCoordinator?>()
        ?.state
        .activeMembership;
    if (membership == null ||
        membership.role != WorkspaceRole.manager ||
        date.isAfter(DateTime.now()) ||
        !getIt.isRegistered<AttendanceControlsRepository>() ||
        !getIt.isRegistered<EmployeeRepository>()) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: OutlinedButton.icon(
        key: const Key('calendar-set-day-status'),
        icon: const Icon(Icons.edit_calendar_outlined),
        label: Text(context.tr('Set employee day status')),
        onPressed: () => _open(context, membership.workspace.id),
      ),
    );
  }

  Future<void> _open(BuildContext context, String workspaceId) async {
    final result = await showDialog<String>(
      context: context,
      builder: (_) => CalendarDayEmployeeActionDialog(
        workspaceId: workspaceId,
        date: date,
        timezone: timezone,
        controlsRepository: getIt<AttendanceControlsRepository>(),
        employeeRepository: getIt<EmployeeRepository>(),
        teamWorkRepository: getIt.isRegistered<TeamWorkRepository>()
            ? getIt<TeamWorkRepository>()
            : null,
      ),
    );
    if (!context.mounted || result != 'SAVED') return;
    refreshAttendanceViews(context);
  }
}

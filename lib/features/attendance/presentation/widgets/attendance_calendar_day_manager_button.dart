import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/session/session_coordinator.dart';
import 'package:shiftly/features/attendance/domain/entities/attendance_calendar_entry.dart';
import 'package:shiftly/features/attendance/domain/entities/calendar_attendance_status.dart';
import 'package:shiftly/features/attendance/domain/entities/shift_employee_summary.dart';
import 'package:shiftly/features/attendance/domain/repositories/attendance_controls_repository.dart';
import 'package:shiftly/features/attendance/presentation/refresh_attendance_views.dart';
import 'package:shiftly/features/auth/domain/entities/current_user.dart';
import 'package:shiftly/features/employees/domain/repositories/employee_repository.dart';
import 'package:shiftly/features/team_work/domain/team_work_repository.dart';
import 'package:shiftly/features/team_work/presentation/dialogs/edit_attendance_day_dialog.dart';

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
    final membership = context.watch<SessionCoordinator?>()?.state.activeMembership;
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
    final empRepo = getIt<EmployeeRepository>();
    final result = await showDialog<String>(
      context: context,
      builder: (_) => CalendarDayEmployeeActionDialog(
        workspaceId: workspaceId,
        date: date,
        controlsRepository: getIt<AttendanceControlsRepository>(),
        employeeRepository: empRepo,
      ),
    );
    if (!context.mounted || result == null) return;
    if (result == 'SAVED') {
      refreshAttendanceViews(context);
      return;
    }
    if (result.startsWith('RECORD:') && getIt.isRegistered<TeamWorkRepository>()) {
      final memberId = result.substring('RECORD:'.length);
      final employee = await empRepo.getWorkspaceEmployee(workspaceId: workspaceId, membershipId: memberId);
      if (!context.mounted) return;
      final summary = ShiftEmployeeSummary(
        membershipId: memberId,
        profileId: employee.profileId,
        role: WorkspaceRole.employee,
        membershipStatus: MembershipStatus.active,
        fullName: employee.fullName,
        email: employee.email,
        jobTitle: employee.jobTitle,
      );
      final saved = await showDialog<bool>(
        context: context,
        builder: (_) => EditAttendanceDayDialog(
          entry: AttendanceCalendarEntry(
            employeeMembershipId: memberId,
            employee: summary,
            status: CalendarAttendanceStatus.weekOff,
          ),
          date: date,
          workspaceId: workspaceId,
          timezone: timezone,
          manager: true,
          repository: getIt<TeamWorkRepository>(),
        ),
      );
      if (saved == true && context.mounted) refreshAttendanceViews(context);
    }
  }
}

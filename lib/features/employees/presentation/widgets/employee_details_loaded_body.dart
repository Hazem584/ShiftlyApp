import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/models/employee.dart';
import 'package:shiftly/core/utils/workspace_time.dart';
import 'package:shiftly/features/attendance/domain/repositories/attendance_calendar_repository.dart';
import 'package:shiftly/features/employees/presentation/widgets/employee_details_header.dart';
import 'package:shiftly/features/employees/presentation/widgets/employee_profile_tab_pages.dart';
import 'package:shiftly/features/team_work/domain/team_work_repository.dart';
import 'package:shiftly/features/team_work/presentation/dialogs/assign_team_task_dialog.dart';

import '../cubit/team_month_cubit.dart';

class EmployeeDetailsLoadedBody extends StatelessWidget {
  const EmployeeDetailsLoadedBody({
    required this.employee,
    required this.workspaceId,
    required this.membershipId,
    required this.timezone,
    super.key,
  });

  final Employee employee;
  final String workspaceId, membershipId, timezone;

  @override
  Widget build(BuildContext context) {
    final active = employee.employmentStatus == EmploymentStatus.active;
    final canAssign = active && getIt.isRegistered<TeamWorkRepository>();
    return BlocProvider<TeamMonthCubit>(
      create: (_) => TeamMonthCubit(
        getIt<AttendanceCalendarRepository>(),
        getIt<TeamTools>(),
        workspaceId,
        membershipId,
        timezone,
        WorkspaceTime.inWorkspace(DateTime.now().toUtc(), timezone),
      )..load(),
      child: DefaultTabController(
        length: 6,
        child: NestedScrollView(
          headerSliverBuilder: (ctx, _) => [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 4),
                child: EmployeeDetailsHeader(
                  employee: employee,
                  onAssignTask: canAssign
                      ? () => showAssignTeamTaskDialog(
                          context,
                          workspaceId: workspaceId,
                          initial: [employee],
                        )
                      : null,
                ),
              ),
            ),
          ],
          body: Column(
            children: [
              TabBar(
                key: const Key('employee-profile-tabs'),
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                tabs: [
                  Tab(text: context.tr('Overview')),
                  Tab(text: context.tr('Payroll')),
                  Tab(text: context.tr('Schedule')),
                  Tab(text: context.tr('Documents')),
                  Tab(text: context.tr('Attendance')),
                  Tab(text: context.tr('Activity & notes')),
                ],
              ),
              Expanded(
                child: TabBarView(
                  children: buildEmployeeProfilePages(
                    context,
                    employee: employee,
                    workspaceId: workspaceId,
                    membershipId: membershipId,
                    timezone: timezone,
                    active: active,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

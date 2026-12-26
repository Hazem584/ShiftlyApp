import 'package:flutter/material.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/models/employee.dart';
import 'package:shiftly/features/employees/presentation/widgets/employee_details_header.dart';
import 'package:shiftly/features/employees/presentation/widgets/employee_profile_tab_pages.dart';
import 'package:shiftly/features/team_work/domain/team_work_repository.dart';
import 'package:shiftly/features/team_work/presentation/dialogs/assign_team_task_dialog.dart';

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
    return DefaultTabController(
      length: 4,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 4),
            child: EmployeeDetailsHeader(
              employee: employee,
              onAssignTask: canAssign
                  ? () => showAssignTeamTaskDialog(
                      context,
                      workspaceId: workspaceId,
                    )
                  : null,
            ),
          ),
          TabBar(
            key: const Key('employee-profile-tabs'),
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              Tab(text: context.tr('Overview')),
              Tab(text: context.tr('Payroll')),
              Tab(text: context.tr('Schedule')),
              Tab(text: context.tr('Documents')),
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
    );
  }
}

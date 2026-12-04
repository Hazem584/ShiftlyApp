import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/models/employee.dart';
import 'package:shiftly/core/session/session_coordinator.dart';
import 'package:shiftly/core/theme/app_theme.dart';
import 'package:shiftly/features/auth/domain/entities/workspace_role.dart';
import 'package:shiftly/features/employees/presentation/widgets/employee_compensation_card.dart';
import 'package:shiftly/features/employees/presentation/widgets/employee_details_header.dart';
import 'package:shiftly/features/employees/presentation/widgets/employee_information_sections.dart';
import 'package:shiftly/features/employees/presentation/widgets/employee_role_department_action.dart';
import 'package:shiftly/features/employees/presentation/widgets/employee_schedule_cards.dart';
import 'package:shiftly/features/employees/presentation/widgets/employee_status_action.dart';
import 'package:shiftly/features/employees/presentation/widgets/employee_work_section.dart';

class EmployeeDetailsLoadedBody extends StatelessWidget {
  const EmployeeDetailsLoadedBody({
    required this.employee,
    required this.workspaceId,
    required this.membershipId,
    required this.timezone,
    super.key,
  });

  final Employee employee;
  final String workspaceId;
  final String membershipId;
  final String timezone;

  @override
  Widget build(BuildContext context) {
    final active = employee.employmentStatus == EmploymentStatus.active;
    final suspended = employee.employmentStatus == EmploymentStatus.suspended;
    final member = context.watch<SessionCoordinator?>()?.state.activeMembership;
    final isOwnerManager = member?.role == WorkspaceRole.manager;
    final canViewPayroll =
        member == null || isOwnerManager ||
        (member.myPermissions['view_payroll'] ?? (member.role == WorkspaceRole.hr));
    final canManageEmployees =
        member == null || isOwnerManager ||
        (member.myPermissions['manage_employees'] ?? (member.role == WorkspaceRole.hr));

    return ListView(
      key: const Key('employee-details-content'),
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 30),
      children: [
        EmployeeDetailsHeader(employee: employee),
        const SizedBox(height: AppSpacing.l),
        EmployeeContactSection(employee: employee),
        const SizedBox(height: AppSpacing.l),
        EmployeeWorkSection(employee: employee),
        if (active && canManageEmployees && employee.role != EmployeeRole.manager) ...[
          const SizedBox(height: AppSpacing.m),
          OutlinedButton.icon(
            key: const Key('edit-employee-role-department'),
            onPressed: () => editEmployeeRoleAndDepartment(
              context,
              employee: employee,
              workspaceId: workspaceId,
              membershipId: membershipId,
              isOwnerManager: isOwnerManager,
            ),
            icon: const Icon(Icons.manage_accounts_outlined),
            label: Text(context.tr('Edit role & department')),
          ),
        ],
        if (canViewPayroll) ...[
          const SizedBox(height: AppSpacing.l),
          EmployeeCompensationCard(
            employee: employee,
            workspaceId: workspaceId,
            membershipId: membershipId,
            canEdit: active,
          ),
        ],
        const SizedBox(height: AppSpacing.l),
        ...buildEmployeeScheduleCards(
          context,
          employee: employee,
          workspaceId: workspaceId,
          membershipId: membershipId,
          timezone: timezone,
          canEdit: active,
        ),
        if (active || suspended)
          FilledButton.tonalIcon(
            key: Key(active ? 'deactivate-employee' : 'reactivate-employee'),
            onPressed: () => changeEmployeeMembershipStatus(
              context,
              workspaceId: workspaceId,
              membershipId: membershipId,
              employee: employee,
            ),
            icon: Icon(active ? Icons.person_off_outlined : Icons.person_add_alt_rounded),
            label: Text(context.tr(active ? 'Deactivate employee' : 'Reactivate employee')),
          ),
      ],
    );
  }
}

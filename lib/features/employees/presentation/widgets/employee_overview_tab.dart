import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/models/employee.dart';
import 'package:shiftly/core/theme/app_theme.dart';
import 'package:shiftly/features/employees/presentation/widgets/employee_field_tracking_card.dart';
import 'package:shiftly/features/employees/presentation/widgets/employee_information_sections.dart';
import 'package:shiftly/features/employees/presentation/widgets/employee_status_action.dart';
import 'package:shiftly/features/employees/presentation/widgets/employee_trusted_device_card.dart';
import 'package:shiftly/features/employees/presentation/widgets/employee_work_section.dart';

class EmployeeOverviewTab extends StatelessWidget {
  const EmployeeOverviewTab({
    required this.employee,
    required this.workspaceId,
    required this.membershipId,
    super.key,
  });

  final Employee employee;
  final String workspaceId;
  final String membershipId;

  @override
  Widget build(BuildContext context) {
    final active = employee.employmentStatus == EmploymentStatus.active;
    final suspended = employee.employmentStatus == EmploymentStatus.suspended;
    return ListView(
      key: const Key('employee-details-content'),
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 30),
      children: [
        EmployeeContactSection(employee: employee),
        const SizedBox(height: AppSpacing.l),
        EmployeeWorkSection(employee: employee),
        const SizedBox(height: AppSpacing.l),
        EmployeeFieldTrackingCard(
          employee: employee,
          workspaceId: workspaceId,
          membershipId: membershipId,
        ),
        if (employee.hasTrustedDevice) ...[
          const SizedBox(height: AppSpacing.l),
          EmployeeTrustedDeviceCard(
            employee: employee,
            workspaceId: workspaceId,
            membershipId: membershipId,
          ),
        ],
        if (active || suspended) ...[
          const SizedBox(height: AppSpacing.l),
          FilledButton.tonalIcon(
            key: Key(active ? 'deactivate-employee' : 'reactivate-employee'),
            onPressed: () => changeEmployeeMembershipStatus(
              context,
              workspaceId: workspaceId,
              membershipId: membershipId,
              employee: employee,
            ),
            icon: Icon(
              active ? Icons.person_off_outlined : Icons.person_add_alt_rounded,
            ),
            label: Text(
              context.tr(
                active ? 'Deactivate employee' : 'Reactivate employee',
              ),
            ),
          ),
        ],
      ],
    );
  }
}

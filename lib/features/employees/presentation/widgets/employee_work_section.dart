import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/models/employee.dart';
import 'package:shiftly/features/employees/presentation/widgets/employee_detail.dart';
import 'package:shiftly/features/employees/presentation/widgets/employee_information_section.dart';

class EmployeeWorkSection extends StatelessWidget {
  const EmployeeWorkSection({super.key, required this.employee});

  final Employee employee;

  @override
  Widget build(BuildContext context) => EmployeeInformationSection(
    title: context.tr('Work details'),
    rows: [
      EmployeeDetail(
        icon: Icons.work_outline_rounded,
        title: context.tr('Employment status'),
        value: context.tr(_employmentLabel(employee.employmentStatus)),
      ),
      EmployeeDetail(
        icon: Icons.badge_outlined,
        title: context.tr('Job title'),
        value: employee.displayJobTitle,
      ),
      EmployeeDetail(
        icon: Icons.admin_panel_settings_outlined,
        title: context.tr('Role'),
        value: context.tr(employee.role.labelKey),
      ),
      EmployeeDetail(
        icon: Icons.account_tree_outlined,
        title: context.tr('Department'),
        value: employee.departmentName ?? context.tr('Unassigned'),
      ),
      EmployeeDetail(
        icon: Icons.calendar_today_outlined,
        title: context.tr('Joined'),
        value: employee.startDate == null
            ? context.tr('Not provided')
            : '${employee.startDate!.day}/${employee.startDate!.month}/${employee.startDate!.year}',
      ),
    ],
  );

  String _employmentLabel(EmploymentStatus status) => switch (status) {
    EmploymentStatus.active => 'Active',
    EmploymentStatus.suspended => 'Suspended',
    EmploymentStatus.onLeave => 'On leave',
    EmploymentStatus.unknown => 'Unknown',
  };
}

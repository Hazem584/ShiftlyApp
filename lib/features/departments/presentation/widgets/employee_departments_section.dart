import 'package:flutter/material.dart';

import 'employee_departments_section_state.dart';

class EmployeeDepartmentsSection extends StatefulWidget {
  const EmployeeDepartmentsSection({
    required this.workspaceId,
    required this.membershipId,
    super.key,
  });

  final String workspaceId;
  final String membershipId;

  @override
  State<EmployeeDepartmentsSection> createState() =>
      EmployeeDepartmentsSectionState();
}

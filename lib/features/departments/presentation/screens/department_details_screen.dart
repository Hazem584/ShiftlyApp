import 'package:flutter/material.dart';
import 'package:shiftly/features/departments/domain/entities/department_item.dart';

import 'department_details_screen_state.dart';

class DepartmentDetailsScreen extends StatefulWidget {
  const DepartmentDetailsScreen({
    required this.workspaceId,
    required this.departmentId,
    required this.allDepartments,
    super.key,
  });

  final String workspaceId;
  final String departmentId;
  final List<DepartmentItem> allDepartments;

  @override
  State<DepartmentDetailsScreen> createState() =>
      DepartmentDetailsScreenState();
}

import 'package:flutter/material.dart';
import 'package:shiftly/features/departments/domain/entities/department_item.dart';

import 'department_editor_screen_state.dart';

class DepartmentEditorScreen extends StatefulWidget {
  const DepartmentEditorScreen({
    required this.workspaceId,
    required this.allDepartments,
    this.existing,
    super.key,
  });

  final String workspaceId;
  final List<DepartmentItem> allDepartments;
  final DepartmentItem? existing;

  @override
  State<DepartmentEditorScreen> createState() => DepartmentEditorScreenState();
}

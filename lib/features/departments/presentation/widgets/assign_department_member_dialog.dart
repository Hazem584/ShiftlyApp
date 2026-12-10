import 'package:flutter/material.dart';

import 'assign_department_member_dialog_state.dart';

class AssignDepartmentMemberDialog extends StatefulWidget {
  const AssignDepartmentMemberDialog({
    required this.workspaceId,
    this.fixedDepartmentId,
    this.fixedMemberId,
    super.key,
  });

  final String workspaceId;
  final String? fixedDepartmentId;
  final String? fixedMemberId;

  @override
  State<AssignDepartmentMemberDialog> createState() =>
      AssignDepartmentMemberDialogState();
}

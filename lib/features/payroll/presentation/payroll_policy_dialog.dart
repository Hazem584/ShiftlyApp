import 'package:flutter/material.dart';
import 'package:shiftly/features/payroll/domain/payroll_repository.dart';

import 'payroll_policy_dialog_state.dart';

class PayrollPolicyDialog extends StatefulWidget {
  const PayrollPolicyDialog({
    required this.workspaceId,
    required this.initial,
    super.key,
  });

  final String workspaceId;
  final WorkspacePayrollPolicy initial;

  @override
  State<PayrollPolicyDialog> createState() => PayrollPolicyDialogState();
}

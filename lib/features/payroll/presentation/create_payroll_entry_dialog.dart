import 'package:flutter/material.dart';

import 'create_payroll_entry_dialog_state.dart';

class CreatePayrollEntryDialog extends StatefulWidget {
  const CreatePayrollEntryDialog({
    required this.workspaceId,
    required this.currency,
    required this.employees,
    this.fixedEmployeeId,
    super.key,
  });

  final String workspaceId;
  final String currency;
  final List<(String, String)> employees;
  final String? fixedEmployeeId;

  @override
  State<CreatePayrollEntryDialog> createState() =>
      CreatePayrollEntryDialogState();
}

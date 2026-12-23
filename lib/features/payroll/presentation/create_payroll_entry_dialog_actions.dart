import 'package:flutter/material.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/error/api_error_parser.dart';
import 'package:shiftly/core/utils/workspace_time.dart';
import 'package:shiftly/features/payroll/domain/payroll_repository.dart';

import 'create_payroll_entry_dialog.dart';

abstract class CreatePayrollEntryDialogActions
    extends State<CreatePayrollEntryDialog> {
  late String? employeeId =
      widget.fixedEmployeeId ??
      (widget.employees.isNotEmpty ? widget.employees.first.$1 : null);
  String kind = 'BONUS';
  DateTime date = DateTime.now();
  final amount = TextEditingController();
  final reason = TextEditingController();
  bool saving = false;
  String? error;

  @override
  void dispose() {
    amount.dispose();
    reason.dispose();
    super.dispose();
  }

  Future<void> pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: date,
      firstDate: DateTime(date.year - 1),
      lastDate: DateTime(date.year + 1, 12, 31),
    );
    if (picked != null && mounted) setState(() => date = picked);
  }

  Future<void> save() async {
    final amount = double.tryParse(this.amount.text.trim());
    final reason = this.reason.text.trim();
    if (employeeId == null || amount == null || amount <= 0 || reason.isEmpty) {
      setState(() => error = 'Enter a valid amount and reason.');
      return;
    }
    setState(() => (saving = true, error = null));
    try {
      await getIt<PayrollRepository>().createEntry(
        widget.workspaceId,
        employeeMembershipId: employeeId!,
        kind: kind,
        amount: amount,
        effectiveDate: WorkspaceTime.localDateKey(
          year: date.year,
          month: date.month,
          day: date.day,
        ),
        reason: reason,
      );
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(
          () => (saving = false, error = ApiErrorParser.parse(e).message),
        );
      }
    }
  }
}

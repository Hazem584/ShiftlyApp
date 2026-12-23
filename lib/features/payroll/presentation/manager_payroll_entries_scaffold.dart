import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/payroll/domain/payroll_models.dart';
import 'package:shiftly/features/payroll/presentation/create_payroll_entry_dialog.dart';
import 'package:shiftly/features/payroll/presentation/manager_payroll_entries_body.dart';
import 'package:shiftly/features/payroll/presentation/payroll_policy_dialog.dart';

Widget buildManagerPayrollScaffold({
  required BuildContext context,
  required String workspaceId,
  required String? employeeId,
  required String? employeeName,
  required WorkspacePayrollPolicy policy,
  required List<(String, String)> employees,
  required String filter,
  required bool loading,
  required bool busy,
  required String? error,
  required List<PayrollEntry> visible,
  required Future<void> Function(Widget) onOpenDialog,
  required Future<void> Function() onRefresh,
  required ValueChanged<String> onFilterChanged,
  required Future<void> Function(String, String) onReview,
  required Future<void> Function(String) onCancel,
}) {
  return Scaffold(
    appBar: AppBar(
      title: Text(employeeName ?? context.tr('Advances, bonuses & penalties')),
      actions: [
        IconButton(
          tooltip: context.tr('Lateness policy'),
          icon: const Icon(Icons.policy_outlined),
          onPressed: () => onOpenDialog(
            PayrollPolicyDialog(workspaceId: workspaceId, initial: policy),
          ),
        ),
      ],
    ),
    bottomNavigationBar: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        child: FilledButton.icon(
          key: const Key('add-payroll-entry'),
          onPressed: loading
              ? null
              : () => onOpenDialog(
                  CreatePayrollEntryDialog(
                    workspaceId: workspaceId,
                    currency: policy.currency,
                    employees: employees,
                    fixedEmployeeId: employeeId,
                  ),
                ),
          icon: const Icon(Icons.add_rounded),
          label: Text(context.tr('Add payroll adjustment')),
        ),
      ),
    ),
    body: buildManagerPayrollEntriesBody(
      context: context,
      workspaceId: workspaceId,
      currency: policy.currency,
      filter: filter,
      loading: loading,
      busy: busy,
      error: error,
      visible: visible,
      onRefresh: onRefresh,
      onFilterChanged: onFilterChanged,
      onReview: onReview,
      onCancel: onCancel,
    ),
  );
}

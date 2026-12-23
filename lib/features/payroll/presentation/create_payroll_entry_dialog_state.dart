import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/utils/workspace_time.dart';

import 'create_payroll_entry_dialog_actions.dart';
import 'payroll_entry_kind_picker.dart';

class CreatePayrollEntryDialogState extends CreatePayrollEntryDialogActions {
  List<Widget> options(BuildContext context) => [
    if (widget.fixedEmployeeId == null) ...[
      DropdownButtonFormField<String>(
        initialValue: employeeId,
        isExpanded: true,
        decoration: InputDecoration(labelText: context.tr('Employee')),
        items: [
          for (final emp in widget.employees)
            DropdownMenuItem(value: emp.$1, child: Text(emp.$2)),
        ],
        onChanged: saving ? null : (v) => setState(() => employeeId = v),
      ),
      const SizedBox(height: 12),
    ],
    payrollEntryKindPicker(
      context,
      kind,
      saving,
      (v) => setState(() => kind = v),
    ),
    const SizedBox(height: 12),
  ];

  @override
  Widget build(BuildContext context) {
    final dateKey = WorkspaceTime.localDateKey(
      year: date.year,
      month: date.month,
      day: date.day,
    );
    return AlertDialog(
      title: Text(context.tr('Add payroll adjustment')),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ...options(context),
              TextField(
                controller: amount,
                enabled: !saving,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: '${context.tr('Amount')} (${widget.currency})',
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: saving ? null : pickDate,
                icon: const Icon(Icons.calendar_today_outlined, size: 18),
                label: Text(dateKey),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: reason,
                enabled: !saving,
                maxLines: 2,
                maxLength: 500,
                decoration: InputDecoration(labelText: context.tr('Reason')),
              ),
              if (error != null) ...[
                const SizedBox(height: 8),
                Text(
                  context.tr(error!),
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: saving ? null : () => Navigator.pop(context, false),
          child: Text(context.tr('Cancel')),
        ),
        FilledButton(
          key: const Key('save-payroll-entry'),
          onPressed: saving ? null : save,
          child: Text(context.tr(saving ? 'Saving…' : 'Save')),
        ),
      ],
    );
  }
}

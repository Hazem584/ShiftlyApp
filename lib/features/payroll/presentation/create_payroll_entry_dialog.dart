import 'package:flutter/material.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/error/api_error_parser.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/utils/workspace_time.dart';
import 'package:shiftly/features/payroll/domain/payroll_repository.dart';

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
      _CreatePayrollEntryDialogState();
}

class _CreatePayrollEntryDialogState extends State<CreatePayrollEntryDialog> {
  late String? _employeeId =
      widget.fixedEmployeeId ??
      (widget.employees.isNotEmpty ? widget.employees.first.$1 : null);
  String _kind = 'BONUS';
  DateTime _date = DateTime.now();
  final _amount = TextEditingController();
  final _reason = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _amount.dispose();
    _reason.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(_date.year - 1),
      lastDate: DateTime(_date.year + 1, 12, 31),
    );
    if (picked != null && mounted) setState(() => _date = picked);
  }

  Future<void> _save() async {
    final amount = double.tryParse(_amount.text.trim());
    final reason = _reason.text.trim();
    if (_employeeId == null ||
        amount == null ||
        amount <= 0 ||
        reason.isEmpty) {
      setState(() => _error = 'Enter a valid amount and reason.');
      return;
    }
    setState(() => (_saving = true, _error = null));
    try {
      await getIt<PayrollRepository>().createEntry(
        widget.workspaceId,
        employeeMembershipId: _employeeId!,
        kind: _kind,
        amount: amount,
        effectiveDate: WorkspaceTime.localDateKey(
          year: _date.year,
          month: _date.month,
          day: _date.day,
        ),
        reason: reason,
      );
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(
          () => (_saving = false, _error = ApiErrorParser.parse(e).message),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateKey = WorkspaceTime.localDateKey(
      year: _date.year,
      month: _date.month,
      day: _date.day,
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
              if (widget.fixedEmployeeId == null) ...[
                DropdownButtonFormField<String>(
                  initialValue: _employeeId,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: context.tr('Employee'),
                  ),
                  items: [
                    for (final emp in widget.employees)
                      DropdownMenuItem(value: emp.$1, child: Text(emp.$2)),
                  ],
                  onChanged: _saving
                      ? null
                      : (v) => setState(() => _employeeId = v),
                ),
                const SizedBox(height: 12),
              ],
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  for (final k in const [
                    ('BONUS', 'Bonus'),
                    ('PENALTY', 'Administrative penalty'),
                    ('ADVANCE', 'Salary advance'),
                  ])
                    ChoiceChip(
                      label: Text(context.tr(k.$2)),
                      selected: _kind == k.$1,
                      onSelected: _saving
                          ? null
                          : (_) => setState(() => _kind = k.$1),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _amount,
                enabled: !_saving,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: '${context.tr('Amount')} (${widget.currency})',
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _saving ? null : _pickDate,
                icon: const Icon(Icons.calendar_today_outlined, size: 18),
                label: Text(dateKey),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _reason,
                enabled: !_saving,
                maxLines: 2,
                maxLength: 500,
                decoration: InputDecoration(labelText: context.tr('Reason')),
              ),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(
                  context.tr(_error!),
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context, false),
          child: Text(context.tr('Cancel')),
        ),
        FilledButton(
          key: const Key('save-payroll-entry'),
          onPressed: _saving ? null : _save,
          child: Text(context.tr(_saving ? 'Saving…' : 'Save')),
        ),
      ],
    );
  }
}

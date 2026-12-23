import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import '../../domain/salary_expense_category.dart';
import 'salary_expense_category_wrap.dart';
import 'salary_expense_form_fields.dart';
import 'salary_expense_form_sheet.dart';

class SalaryExpenseFormSheetState extends State<SalaryExpenseFormSheet> {
  late final _title = TextEditingController(text: widget.initial?.title ?? '');
  late final _amount = TextEditingController(
    text: widget.initial == null
        ? ''
        : widget.initial!.amount.toStringAsFixed(2),
  );
  late final _note = TextEditingController(text: widget.initial?.note ?? '');
  late SalaryExpenseCategory _category =
      widget.initial?.category ?? SalaryExpenseCategory.other;
  late bool _isPaid = widget.initial?.isPaid ?? false;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  void _submit() {
    final title = _title.text.trim();
    final amount = double.tryParse(_amount.text.trim().replaceAll(',', '.'));
    if (title.isEmpty || amount == null || amount <= 0) {
      setState(() => _error = 'Enter a valid title and positive amount.');
      return;
    }
    Navigator.of(context).pop((
      title: title,
      amount: amount,
      category: _category,
      note: _note.text.trim().isEmpty ? null : _note.text.trim(),
      isPaid: _isPaid,
    ));
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        20,
        4,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.tr(widget.initial == null ? 'Add expense' : 'Edit expense'),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          buildSalaryExpenseFormTextFields(
            context,
            title: _title,
            amount: _amount,
          ),
          const SizedBox(height: 12),
          buildSalaryExpenseCategoryWrap(
            context,
            selected: _category,
            onSelected: (c) => setState(() => _category = c),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _note,
            decoration: InputDecoration(
              labelText: context.tr('Note (optional)'),
            ),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(context.tr('Mark as paid')),
            value: _isPaid,
            onChanged: (v) => setState(() => _isPaid = v),
          ),
          if (_error != null)
            Text(
              context.tr(_error!),
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          const SizedBox(height: 8),
          FilledButton(
            key: const Key('salary-expense-save-btn'),
            onPressed: _submit,
            child: Text(context.tr('Save expense')),
          ),
        ],
      ),
    ),
  );
}

import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import '../../domain/budget_math.dart';
import 'budget_category_fields.dart';
import 'budget_dates.dart';
import 'budget_draft.dart';
import 'budget_form_title.dart';
import 'salary_expense_form_fields.dart';
import 'salary_expense_form_sheet.dart';

class SalaryExpenseFormSheetState extends State<SalaryExpenseFormSheet> {
  late final d = BudgetDraft(widget.cubit, widget.initial);
  bool saving = false;
  String? error;
  void update() => setState(() {});
  Future<void> save() async {
    if (parseMoney(d.amount) == null || d.title.trim().isEmpty) {
      return setState(() => error = 'Enter a valid title and positive amount.');
    }
    if (d.frequency != null && (d.length < 2 || d.length > 520)) {
      return setState(() => error = 'Payments (2–520)');
    }
    setState(() => saving = true);
    final ok = await d.save();
    if (!mounted) return;
    if (ok) return Navigator.pop(context);
    final message = d.c.state.error ?? 'Please try again';
    setState(() => (saving = false, error = message));
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !saving,
    child: SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          8,
          20,
          20 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: AbsorbPointer(
          absorbing: saving,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              budgetFormTitle(context, widget.initial == null),
              buildSalaryExpenseFormTextFields(context, d),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(context.tr('Mark as paid')),
                value: d.paid,
                onChanged: (v) => setState(() => d.paid = v),
              ),
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                shape: const Border(),
                collapsedShape: const Border(),
                childrenPadding: const EdgeInsets.symmetric(vertical: 8),
                initiallyExpanded: widget.initial != null,
                title: Text(context.tr('Category, dates and repeat')),
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 12,
                    children: [
                      budgetCategories(context, d, update),
                      budgetDates(context, d, update),
                      TextFormField(
                        initialValue: d.note,
                        maxLength: 500,
                        onChanged: (v) => d.note = v,
                        decoration: InputDecoration(
                          labelText: context.tr('Note (optional)'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              if (error != null)
                Text(
                  context.tr(error!),
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              FilledButton(
                key: const Key('salary-expense-save-btn'),
                onPressed: saving ? null : save,
                child: Text(context.tr('Save expense')),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

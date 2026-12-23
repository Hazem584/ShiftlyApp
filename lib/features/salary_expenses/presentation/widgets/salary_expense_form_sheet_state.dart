import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import '../../domain/budget_math.dart';
import 'budget_category_fields.dart';
import 'budget_dates.dart';
import 'budget_draft.dart';
import 'salary_expense_form_fields.dart';
import 'salary_expense_form_layout.dart';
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
    setState(() {
      saving = false;
      error = d.c.state.error ?? 'Please try again';
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return PopScope(
      canPop: !saving,
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
          child: AbsorbPointer(
            absorbing: saving,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 14,
                      children: [
                        buildExpenseSheetHeader(context, isEdit: widget.initial != null),
                        buildSalaryExpenseFormTextFields(context, d),
                        buildExpensePaidSwitch(context, paid: d.paid, onChanged: (v) => setState(() => d.paid = v)),
                        budgetCategories(context, d, update),
                        ExpansionTile(
                          tilePadding: EdgeInsets.zero,
                          shape: const Border(),
                          collapsedShape: const Border(),
                          childrenPadding: const EdgeInsets.only(top: 10, bottom: 8),
                          initiallyExpanded: widget.initial != null,
                          title: Text(context.tr('Dates, repeat & note (optional)')),
                          children: [
                            budgetDates(context, d, update),
                            const SizedBox(height: 12),
                            TextFormField(
                              initialValue: d.note, maxLength: 500, onChanged: (v) => d.note = v,
                              decoration: InputDecoration(labelText: context.tr('Note (optional)'), hintText: context.tr('Any extra details...'), counterText: ''),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 8,
                    children: [
                      if (error != null) Text(context.tr(error!), style: TextStyle(color: colors.error)),
                      FilledButton(key: const Key('salary-expense-save-btn'), onPressed: saving ? null : save, child: Text(context.tr('Save expense'))),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

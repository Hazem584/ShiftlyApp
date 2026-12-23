import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import '../../domain/budget_math.dart';
import '../cubit/salary_expenses_cubit.dart';
import 'budget_draft.dart';
import 'expense_fields.dart';
import 'salary_expense_form_sheet.dart';

class SalaryExpenseFormSheetState extends State<SalaryExpenseFormSheet> {
  late final d = BudgetDraft(widget.cubit, widget.initial);
  final cache = <String, Future<SalaryExpensesState>>{};
  bool saving = false;
  String? error;
  void update() => setState(() {});

  Future<void> save() async {
    if (parseMoney(d.amount) == null || d.title.trim().isEmpty) {
      return setState(() => error = 'Enter a valid title and positive amount.');
    }
    if (!d.ongoing && d.frequency != null && (d.length < 2 || d.length > 520)) {
      return setState(() => error = 'Payments (2–520)');
    }
    setState(() => saving = true);
    final ok = await d.save();
    if (ok &&
        d.c.payday != null &&
        !d.c.isClosed &&
        d.target != d.c.state.cycle?.start) {
      await d.c.select(d.target);
    }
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
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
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
                      children: expenseFields(context, d, update, cache),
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
                      if (error != null)
                        Text(
                          context.tr(error!),
                          style: TextStyle(color: colors.error),
                        ),
                      FilledButton(
                        key: const Key('salary-expense-save-btn'),
                        onPressed: saving ? null : save,
                        child: Text(context.tr('Save expense')),
                      ),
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

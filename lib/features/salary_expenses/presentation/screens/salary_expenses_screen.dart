import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import '../../domain/salary_expenses_repository.dart';
import '../budget_alerts.dart';
import '../budget_preferences.dart';
import '../cubit/salary_expenses_cubit.dart';
import '../widgets/budget_copy.dart';
import '../widgets/budget_settings.dart';
import '../widgets/salary_expense_form_sheet.dart';
import 'salary_expenses_body.dart';

class SalaryExpensesScreen extends StatelessWidget {
  const SalaryExpensesScreen({
    required this.repository,
    required this.workspaceId,
    required this.year,
    required this.month,
    required this.netPayable,
    required this.currency,
    this.settings,
    super.key,
  });
  final SalaryExpensesRepository repository;
  final String workspaceId, currency;
  final int year, month;
  final double netPayable;
  final BudgetPreferences? settings;
  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => SalaryExpensesCubit(
      repository: repository,
      workspaceId: workspaceId,
      year: year,
      month: month,
      netPayable: netPayable,
      currency: currency,
    )..load(),
    child: BlocConsumer<SalaryExpensesCubit, SalaryExpensesState>(
      listenWhen: (a, b) =>
          a.busy && !b.busy && b.ready && settings?.notify == true,
      listener: (context, s) => unawaited(
        syncBudgetAlerts(settings!, s, AppLocalizations.of(context)),
      ),
      builder: (context, s) {
        final c = context.read<SalaryExpensesCubit>();
        final disabled = s.busy || !s.ready;
        return Scaffold(
          appBar: AppBar(
            leading: settings == null
                ? null
                : BackButton(
                    onPressed: () =>
                        Navigator.of(context, rootNavigator: true).maybePop(),
                  ),
            title: Text(context.tr('My budget')),
            actions: [
              IconButton(
                tooltip: context.tr('Hide amounts'),
                onPressed: disabled ? null : c.hide,
                icon: Icon(s.hidden ? Icons.visibility_off : Icons.visibility),
              ),
              IconButton(
                tooltip: context.tr('Copy previous month'),
                onPressed: disabled ? null : () => previewCopy(context, c),
                icon: const Icon(Icons.copy_all_outlined),
              ),
              if (settings != null)
                IconButton(
                  tooltip: context.tr('Settings'),
                  onPressed: disabled
                      ? null
                      : () => budgetSettings(context, settings!, c),
                  icon: const Icon(Icons.settings_outlined),
                ),
            ],
          ),
          bottomNavigationBar: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: FilledButton.icon(
                key: const Key('salary-expense-add-fab'),
                onPressed: disabled
                    ? null
                    : () => showSalaryExpenseFormSheet(context, c),
                icon: const Icon(Icons.add),
                label: Text(context.tr('Add expense')),
              ),
            ),
          ),
          body: buildSalaryExpensesBody(context, c, s, settings),
        );
      },
    ),
  );
}

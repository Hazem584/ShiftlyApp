import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import '../../domain/salary_expenses_repository.dart';
import '../cubit/salary_expenses_cubit.dart';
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
    super.key,
  });

  final SalaryExpensesRepository repository;
  final String workspaceId;
  final int year;
  final int month;
  final double netPayable;
  final String currency;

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
    child: BlocBuilder<SalaryExpensesCubit, SalaryExpensesState>(
      builder: (context, state) {
        final cubit = context.read<SalaryExpensesCubit>();
        return Scaffold(
          appBar: AppBar(
            title: Text(context.tr('Salary expenses')),
            actions: [
              IconButton(
                tooltip: context.tr('Copy previous month'),
                onPressed: state.busy ? null : cubit.copyPreviousMonth,
                icon: const Icon(Icons.copy_all_outlined),
              ),
            ],
          ),
          bottomNavigationBar: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: FilledButton.icon(
                key: const Key('salary-expense-add-fab'),
                onPressed: state.busy
                    ? null
                    : () async {
                        final r = await showSalaryExpenseFormSheet(context);
                        if (r != null) {
                          await cubit.add(
                            title: r.title,
                            amount: r.amount,
                            category: r.category,
                            note: r.note,
                            isPaid: r.isPaid,
                          );
                        }
                      },
                icon: const Icon(Icons.add_rounded),
                label: Text(context.tr('Add expense')),
              ),
            ),
          ),
          body: buildSalaryExpensesBody(context, cubit, state),
        );
      },
    ),
  );
}

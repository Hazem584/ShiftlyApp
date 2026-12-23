import 'package:flutter/material.dart';

import '../../domain/salary_expense.dart';
import '../cubit/salary_expenses_cubit.dart';
import 'salary_expense_form_sheet_state.dart';

Future<void> showSalaryExpenseFormSheet(
  BuildContext context,
  SalaryExpensesCubit cubit, {
  SalaryExpense? initial,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  isDismissible: false,
  enableDrag: false,
  builder: (_) => SalaryExpenseFormSheet(cubit, initial: initial),
);

class SalaryExpenseFormSheet extends StatefulWidget {
  const SalaryExpenseFormSheet(this.cubit, {this.initial, super.key});
  final SalaryExpense? initial;
  final SalaryExpensesCubit cubit;
  @override
  State<SalaryExpenseFormSheet> createState() => SalaryExpenseFormSheetState();
}

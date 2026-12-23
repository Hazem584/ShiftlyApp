import 'package:flutter/material.dart';

import '../../domain/salary_expense.dart';
import '../../domain/salary_expense_category.dart';
import 'salary_expense_form_sheet_state.dart';

typedef SalaryExpenseFormResult = ({
  String title,
  double amount,
  SalaryExpenseCategory category,
  String? note,
  bool isPaid,
});

Future<SalaryExpenseFormResult?> showSalaryExpenseFormSheet(
  BuildContext context, {
  SalaryExpense? initial,
}) => showModalBottomSheet<SalaryExpenseFormResult>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => SalaryExpenseFormSheet(initial: initial),
);

class SalaryExpenseFormSheet extends StatefulWidget {
  const SalaryExpenseFormSheet({this.initial, super.key});
  final SalaryExpense? initial;

  @override
  State<SalaryExpenseFormSheet> createState() => SalaryExpenseFormSheetState();
}

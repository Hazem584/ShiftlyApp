import '../domain/salary_expense_category.dart';
import 'cubit/salary_expenses_state.dart';

String? budgetAlertMessage(SalaryExpensesState s) {
  final unpaid = s.items.where((e) => !e.isPaid).length;
  final saved = s.sum(
    s.items.where(
      (e) => e.isPaid && e.category == SalaryExpenseCategory.savings,
    ),
  );
  return s.netPayable > 0 && s.spentRatio >= .8
      ? 'You allocated at least 80% of your income'
      : unpaid >= 3
      ? 'You have several unpaid commitments'
      : saved > (s.info.data['previousSaved'] ?? 0)
      ? 'Your savings exceeded last month'
      : null;
}

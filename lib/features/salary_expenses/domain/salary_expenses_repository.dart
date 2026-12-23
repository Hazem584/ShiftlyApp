import 'salary_expense.dart';
import 'salary_expense_category.dart';
import 'salary_expenses_bundle.dart';

abstract class SalaryExpensesRepository {
  Future<SalaryExpensesBundle> list(String workspaceId, int year, int month);

  Future<SalaryExpense> create({
    required String workspaceId,
    required int year,
    required int month,
    required String title,
    required double amount,
    required SalaryExpenseCategory category,
    String? note,
    bool isPaid = false,
  });

  Future<SalaryExpense> update(
    String id, {
    String? title,
    double? amount,
    SalaryExpenseCategory? category,
    String? note,
    bool? isPaid,
  });

  Future<void> remove(String id);

  Future<List<SalaryExpense>> copyPrevious(
    String workspaceId,
    int year,
    int month,
  );
}

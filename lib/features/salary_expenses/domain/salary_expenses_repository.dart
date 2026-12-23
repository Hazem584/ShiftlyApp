import 'budget_info.dart';
import 'salary_expense.dart';
import 'salary_expense_category.dart';
import 'salary_expenses_bundle.dart';

abstract class SalaryExpensesRepository {
  Future<BudgetSalary> salary(String ws, int year, int month);
  Future<BudgetInfo> overview(String ws, int year, int month);
  Future<void> goal(String ws, Json? data, String? id);
  Future<void> stop(String id);
  Future<SalaryExpensesBundle> list(String workspaceId, int year, int month);

  Future<SalaryExpense> create({
    required String workspaceId,
    required int year,
    required int month,
    required String title,
    required double amount,
    required SalaryExpenseCategory category,
    String? note,
    Json extra = const {},
    bool isPaid = false,
  });

  Future<SalaryExpense> update(
    String id, {
    String? title,
    double? amount,
    SalaryExpenseCategory? category,
    String? note,
    Json extra = const {},
    bool? isPaid,
  });

  Future<void> remove(String id);

  Future<List<SalaryExpense>> copyPrevious(
    String workspaceId,
    int year,
    int month, {
    List<String>? ids,
  });
}

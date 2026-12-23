import '../domain/budget_info.dart';
import '../domain/salary_expense.dart';
import '../domain/salary_expense_category.dart';
import 'budget_reads.dart';
import 'cycle_reads.dart';

class ApiSalaryExpensesRepository extends BudgetReads with CycleReads {
  ApiSalaryExpensesRepository(super.dio);
  @override
  Future<SalaryExpense> create({
    required String workspaceId,
    required int year,
    required int month,
    required String title,
    required double amount,
    required SalaryExpenseCategory category,
    String? note,
    bool isPaid = false,
    Json extra = const {},
  }) async => SalaryExpense.fromJson(
    (await dio.post<Json>(
      budgetPath,
      data: {
        ...extra,
        'workspaceId': workspaceId,
        'year': year,
        'month': month,
        'title': title,
        'amount': amount,
        'category': category.apiValue,
        'note': ?note,
        'isPaid': isPaid,
      },
    )).data!,
  );
  @override
  Future<SalaryExpense> update(
    String id, {
    String? title,
    double? amount,
    SalaryExpenseCategory? category,
    String? note,
    bool? isPaid,
    Json extra = const {},
  }) async => SalaryExpense.fromJson(
    (await dio.patch<Json>(
      '$budgetPath/$id',
      data: {
        ...extra,
        'title': ?title,
        'amount': ?amount,
        'category': ?category?.apiValue,
        'note': ?note,
        'isPaid': ?isPaid,
      },
    )).data!,
  );
  @override
  Future<void> remove(String id) async {
    await dio.delete('$budgetPath/$id');
  }

  @override
  Future<List<SalaryExpense>> copyPrevious(
    String ws,
    int year,
    int month, {
    List<String>? ids,
  }) async {
    final data = (await dio.post<Json>(
      '$budgetPath/copy-previous',
      data: {'workspaceId': ws, 'year': year, 'month': month, 'ids': ?ids},
    )).data!;
    return (data['items'] as List)
        .cast<Json>()
        .map(SalaryExpense.fromJson)
        .toList();
  }
}

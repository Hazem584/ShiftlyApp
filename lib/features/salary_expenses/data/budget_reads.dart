import 'package:dio/dio.dart';

import '../domain/budget_info.dart';
import '../domain/salary_expense.dart';

import '../domain/salary_expenses_bundle.dart';
import '../domain/salary_expenses_repository.dart';

const budgetPath = '/salary-expenses';

abstract class BudgetReads implements SalaryExpensesRepository {
  BudgetReads(this.dio);
  final Dio dio;

  @override
  Future<BudgetSalary> salary(String ws, int y, int m) async {
    final r = (await dio.get<Json>(
      '/dashboard/me',
      queryParameters: {
        'workspaceId': ws,
        'date': '$y-${m.toString().padLeft(2, '0')}-01',
      },
    )).data!;
    final s = r['summary'] as Json;
    return (
      amount: (s['netPayMonth'] as num).toDouble(),
      currency: s['currency'] as String,
      closed: r['payrollClosed'] == true,
    );
  }

  @override
  Future<BudgetInfo> overview(String ws, int y, int m) async => BudgetInfo(
    (await dio.get<Json>(
      '$budgetPath/overview',
      queryParameters: {'workspaceId': ws, 'year': y, 'month': m},
    )).data!,
  );
  @override
  Future<void> goal(String ws, Json? data, String? id) async {
    if (data == null) {
      await dio.delete('$budgetPath/goals/$id');
      return;
    }
    final body = {...data, 'workspaceId': ws};
    if (id == null) {
      await dio.post('$budgetPath/goals', data: body);
    } else {
      await dio.patch('$budgetPath/goals/$id', data: body);
    }
  }

  @override
  Future<void> stop(String id) async {
    await dio.post('$budgetPath/$id/stop');
  }

  @override
  Future<SalaryExpensesBundle> list(String ws, int year, int month) async {
    String? cursor;
    final items = <SalaryExpense>[];
    late SalaryExpensesBundle page;
    do {
      final data = (await dio.get<Json>(
        budgetPath,
        queryParameters: {
          'workspaceId': ws,
          'year': year,
          'month': month,
          'limit': 200,
          'cursor': ?cursor,
        },
      )).data!;
      page = SalaryExpensesBundle.fromJson(data);
      items.addAll(page.items);
      cursor = data['nextCursor'] as String?;
    } while (cursor != null);
    return SalaryExpensesBundle(
      items: items,
      totalExpenses: page.totalExpenses,
      paidExpenses: page.paidExpenses,
      plannedExpenses: page.plannedExpenses,
    );
  }
}

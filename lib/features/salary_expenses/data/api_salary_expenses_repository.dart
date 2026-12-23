import 'package:dio/dio.dart';
import 'package:shiftly/core/network/short_ttl_cache.dart';

import '../domain/salary_expense.dart';
import '../domain/salary_expense_category.dart';
import '../domain/salary_expenses_bundle.dart';
import '../domain/salary_expenses_repository.dart';

class ApiSalaryExpensesRepository implements SalaryExpensesRepository {
  ApiSalaryExpensesRepository(this._dio);
  final Dio _dio;
  final _cache = ShortTtlCache<SalaryExpensesBundle>(
    resource: 'salary-expenses',
  );

  @override
  Future<SalaryExpensesBundle> list(String ws, int year, int month) =>
      _cache.getOrFetch('$ws:$year:$month', () async {
        final res = await _dio.get<Map<String, dynamic>>(
          '/salary-expenses',
          queryParameters: {'workspaceId': ws, 'year': year, 'month': month},
        );
        return SalaryExpensesBundle.fromJson(res.data ?? const {});
      });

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
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/salary-expenses',
      data: {
        'workspaceId': workspaceId,
        'year': year,
        'month': month,
        'title': title.trim(),
        'amount': amount,
        'category': category.apiValue,
        'note': ?note,
        'isPaid': isPaid,
      },
    );
    _cache.clear();
    return SalaryExpense.fromJson(res.data ?? const {});
  }

  @override
  Future<SalaryExpense> update(
    String id, {
    String? title,
    double? amount,
    SalaryExpenseCategory? category,
    String? note,
    bool? isPaid,
  }) async {
    final res = await _dio.patch<Map<String, dynamic>>(
      '/salary-expenses/$id',
      data: {
        'title': ?title,
        'amount': ?amount,
        if (category != null) 'category': category.apiValue,
        'note': ?note,
        'isPaid': ?isPaid,
      },
    );
    _cache.clear();
    return SalaryExpense.fromJson(res.data ?? const {});
  }

  @override
  Future<void> remove(String id) async {
    await _dio.delete<Object?>('/salary-expenses/$id');
    _cache.clear();
  }

  @override
  Future<List<SalaryExpense>> copyPrevious(
    String ws,
    int year,
    int month,
  ) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/salary-expenses/copy-previous',
      data: {'workspaceId': ws, 'year': year, 'month': month},
    );
    _cache.clear();
    final raw = res.data?['items'] as List<dynamic>? ?? const [];
    return raw
        .map((e) => SalaryExpense.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
  }
}

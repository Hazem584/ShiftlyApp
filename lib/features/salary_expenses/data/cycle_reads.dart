import '../domain/budget_info.dart';
import '../domain/budget_math.dart';
import '../domain/cycle_repository.dart';
import '../domain/pay_cycle.dart';
import '../domain/salary_expense.dart';
import 'budget_reads.dart';

mixin CycleReads on BudgetReads implements CycleRepository {
  @override
  Future<CyclePage> cycle(
    String ws,
    DateTime start,
    int day, {
    DateTime? from,
    int? span,
  }) async {
    String? cursor;
    final items = <SalaryExpense>[];
    double? received;
    double opening = 0;
    do {
      final data = (await dio.get<Json>(
        '$budgetPath/cycle',
        queryParameters: {
          'workspaceId': ws,
          'year': start.year,
          'month': start.month,
          'day': span == null ? day : start.day,
          'span': ?span,
          'cursor': ?cursor,
          if (from != null) 'from': isoDay(from),
        },
      )).data!;
      if (cursor == null) {
        received = (data['received'] as num?)?.toDouble();
        opening = (data['opening'] as num).toDouble();
      }
      items.addAll(
        (data['items'] as List).cast<Json>().map(SalaryExpense.fromJson),
      );
      cursor = data['nextCursor'] as String?;
    } while (cursor != null);
    return (items: items, received: received, opening: opening);
  }

  @override
  Future<void> receipt(
    String ws,
    DateTime start,
    double opening,
    double? received, {
    int? span,
  }) async {
    await dio.post(
      '$budgetPath/receipt',
      data: {
        'workspaceId': ws,
        'year': start.year,
        'month': start.month,
        'opening': opening,
        if (span != null) 'slot': start.day,
        'received': received,
      },
    );
  }
}

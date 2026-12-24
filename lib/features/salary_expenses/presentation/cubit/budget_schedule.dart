import 'package:shiftly/features/payroll/domain/book_repository.dart';

import '../../domain/budget_info.dart';
import '../../domain/budget_math.dart';
import '../../domain/pay_cycle.dart';

class BudgetSchedule {
  BudgetSchedule(this.repo, this.ws);
  final BookRepository repo;
  final String ws;
  PayData? rule;
  int? get span => switch (rule?['cadence']) {
    'daily' => 1,
    'weekly' => 7,
    'fortnight' => 14,
    _ => null,
  };
  Future<int> init(DateTime date, int fallback) async {
    final rows = await repo.list(ws, isoDay(date));
    rule = rows.firstOrNull?['rule'];
    return rule?['payday'] ?? fallback;
  }

  Future<List<PayData>> payments(DateTime from) async {
    if (span == null) return [];
    return payRows(
      (await repo.read(
        ws,
        '/forecast',
        query: {'date': isoDay(from)},
      ))['payments'],
    );
  }

  DateTime anchor(DateTime date) {
    final start = DateTime.parse('${rule!["anchor"]}T00:00:00Z');
    return civil(date)
        .subtract(Duration(days: civil(date).difference(start).inDays % span!));
  }

  Future<BudgetSalary> amount(DateTime start) async {
    final earned = span == null
        ? DateTime.utc(start.year, start.month, 0)
        : start;
    final r = (await repo.list(ws, isoDay(earned))).first;
    final info = r['month'];
    final n = r['rule'] == null
        ? info['netPayMonth']
        : r['id'] != null
        ? r['netPayMonth']
        : r['projected'];
    return (
      amount: (n as num).toDouble(),
      currency: info['currency'] as String,
      closed: r['status'] == 'Closed',
    );
  }
}

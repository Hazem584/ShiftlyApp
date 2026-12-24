import 'budget_info.dart';
import 'budget_math.dart';
import 'salary_expense.dart';

DateTime civil(DateTime d) => DateTime.utc(d.year, d.month, d.day);
DateTime paydayAt(int y, int m, int day) =>
    DateTime.utc(y, m, day.clamp(1, DateTime.utc(y, m + 1, 0).day));
DateTime cycleOf(DateTime d, int day) => paydayAt(
  d.year,
  d.month - (d.day < paydayAt(d.year, d.month, day).day ? 1 : 0),
  day,
);
String monthKey(DateTime d) => isoDay(d).substring(0, 7);
typedef CyclePage = ({
  List<SalaryExpense> items,
  double? received,
  double opening,
});

class PayCycle {
  const PayCycle(this.start, this.day, this.received, this.opening);
  final DateTime start;
  final int day;
  final double? received;
  final double opening;
  DateTime get next => paydayAt(start.year, start.month + 1, day);
  DateTime get earned => DateTime.utc(start.year, start.month - 1);
  bool contains(DateTime now) =>
      !civil(now).isBefore(start) && civil(now).isBefore(next);
  double? allowance(double remaining, DateTime now) {
    if (received == null || !contains(now)) return null;
    return cents(remaining).clamp(0, 1 << 52) ~/
        next.difference(civil(now)).inDays /
        100;
  }
}

double goalReserve(List<Json> goals, List<SalaryExpense> items) {
  var reserve = 0;
  for (final g in goals) {
    final target = cents(g['target']), saved = cents(g['saved']);
    final rows = items.where((e) => e.goalId == g['id']);
    final paid = rows
        .where((e) => e.isPaid)
        .fold<int>(0, (a, e) => a + cents(e.amount));
    final planned = rows
        .where((e) => !e.isPaid)
        .fold<int>(0, (a, e) => a + cents(e.amount));
    final need = (cents(g['monthly']) - paid).clamp(
      0,
      (target - saved).clamp(0, 1 << 52),
    );
    if (need > planned) reserve += need - planned;
  }
  return reserve / 100;
}

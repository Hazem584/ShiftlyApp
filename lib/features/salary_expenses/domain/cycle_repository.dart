import 'pay_cycle.dart';

abstract interface class CycleRepository {
  Future<CyclePage> cycle(String ws, DateTime start, int day, {DateTime? from});
  Future<void> receipt(
    String ws,
    DateTime start,
    double opening,
    double? received,
  );
}

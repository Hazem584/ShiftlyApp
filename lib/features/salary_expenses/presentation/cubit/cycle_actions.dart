import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/budget_math.dart';
import '../../domain/cycle_repository.dart';
import '../../domain/pay_cycle.dart';
import 'budget_mutation.dart';
import 'salary_expenses_state.dart';

mixin CycleActions on Cubit<SalaryExpensesState>, BudgetMutation {
  int? payday;
  DateTime Function() clock = DateTime.now;
  DateTime get today => civil(clock());
  DateTime get current => cycleOf(today, payday ?? 1);
  CycleRepository get cycles => repository as CycleRepository;
  Future<void> fetch(int y, int m);
  Future<void> select(DateTime d) => fetch(d.year, d.month);
  Future<void> configure(int day) {
    if (state.busy) return Future.value();
    payday = day;
    return select(current);
  }

  Future<SalaryExpensesState> snapshot(DateTime start) async {
    final day = payday!;
    final earned = DateTime.utc(start.year, start.month - 1);
    final (page, salary, info) = await (
      cycles.cycle(workspaceId, start, day),
      repository.salary(workspaceId, earned.year, earned.month),
      repository.overview(workspaceId, start.year, start.month),
    ).wait;
    return SalaryExpensesState(
      year: start.year,
      month: start.month,
      netPayable: salary.amount,
      currency: salary.currency,
      closed: salary.closed,
      cycle: PayCycle(start, day, page.received, page.opening),
      items: page.items,
      info: info,
      loading: false,
      ready: true,
      hidden: state.hidden,
    );
  }

  @override
  Future<void> reloadCycle() async {
    final fresh = await snapshot(state.cycle!.start);
    if (!isClosed) {
      emit(fresh.copyWith(filter: state.filter, notice: state.notice));
    }
  }

  Future<bool> record(double opening, double? received) => mutate(
    () => cycles.receipt(workspaceId, state.cycle!.start, opening, received),
    sync: true,
  );
  void calendar() => emit(state.copyWith(timeline: true));
  Future<double> carry() async {
    final prev = await snapshot(paydayAt(state.year, state.month - 1, payday!));
    return (cents(prev.cash) -
                cents(prev.plannedExpenses) -
                cents(prev.reserve))
            .clamp(0, 1 << 52) /
        100;
  }
}

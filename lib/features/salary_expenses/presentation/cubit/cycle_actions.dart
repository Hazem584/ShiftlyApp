import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/budget_math.dart';
import '../../domain/cycle_repository.dart';
import '../../domain/pay_cycle.dart';
import 'budget_mutation.dart';
import 'budget_schedule.dart';
import 'salary_expenses_state.dart';

mixin CycleActions on Cubit<SalaryExpensesState>, BudgetMutation {
  int? payday;
  BudgetSchedule? schedule;
  int? get span => schedule?.span;
  DateTime? focus;
  DateTime period(DateTime d) =>
      span == null ? cycleOf(d, payday ?? 1) : schedule!.anchor(d);
  DateTime move(DateTime d, int n) => span == null
      ? paydayAt(d.year, d.month + n, payday!)
      : d.add(Duration(days: n * span!));
  Future<void> start(int day) async {
    try {
      final v = await schedule?.init(today, day);
      if (!isClosed) await configure(v ?? day);
    } catch (e) {
      failure(e);
    }
  }

  DateTime Function() clock = DateTime.now;
  DateTime get today => civil(clock());
  DateTime get current => period(today);
  CycleRepository get cycles => repository as CycleRepository;
  Future<void> fetch(int y, int m);
  Future<void> select(DateTime d) {
    if (!state.busy) focus = d;
    return fetch(d.year, d.month);
  }

  Future<void> configure(int day) {
    if (state.busy) return Future.value();
    payday = day;
    return select(current);
  }

  Future<SalaryExpensesState> snapshot(DateTime start) async {
    final day = payday!;
    final earned = DateTime.utc(start.year, start.month - 1);
    final (page, salary, info) = await (
      cycles.cycle(workspaceId, start, day, span: span),
      schedule?.rule != null
          ? schedule!.amount(start)
          : repository.salary(workspaceId, earned.year, earned.month),
      repository.overview(workspaceId, start.year, start.month),
    ).wait;
    return SalaryExpensesState(
      year: start.year,
      month: start.month,
      netPayable: salary.amount,
      currency: salary.currency,
      closed: salary.closed,
      cycle: PayCycle(start, day, page.received, page.opening, span: span),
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
    () => cycles.receipt(
      workspaceId,
      state.cycle!.start,
      opening,
      received,
      span: span,
    ),
    sync: true,
  );
  void calendar() => emit(state.copyWith(timeline: true));
  Future<double> carry() async {
    final prev = await snapshot(move(state.cycle!.start, -1));
    return (cents(prev.cash) -
                cents(prev.plannedExpenses) -
                cents(prev.reserve))
            .clamp(0, 1 << 52) /
        100;
  }
}

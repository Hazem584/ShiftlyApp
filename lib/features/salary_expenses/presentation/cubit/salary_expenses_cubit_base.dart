import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/error/api_error_parser.dart';

import '../../domain/pay_cycle.dart';
import '../../domain/salary_expenses_repository.dart';
import 'budget_filter.dart';
import 'budget_mutation.dart';
import 'cycle_actions.dart';
import 'salary_expenses_state.dart';

abstract class SalaryExpensesCubitBase extends Cubit<SalaryExpensesState>
    with BudgetMutation, CycleActions {
  SalaryExpensesCubitBase({
    required this.repository,
    required this.workspaceId,
    required int year,
    required int month,
    required double netPayable,
    required String currency,
  }) : super(
         SalaryExpensesState(
           year: year,
           month: month,
           netPayable: netPayable,
           currency: currency,
         ),
       );
  @override
  final SalaryExpensesRepository repository;
  @override
  final String workspaceId;
  Future<void> load() => schedule != null && payday == null
      ? start(1)
      : fetch(state.year, state.month);
  Future<void> changeMonth(int delta) {
    if (state.cycle != null) return select(move(state.cycle!.start, delta));
    final dt = DateTime(state.year, state.month + delta);
    return fetch(dt.year, dt.month);
  }

  @override
  Future<void> fetch(int y, int m) async {
    if (isClosed || state.busy || y < 2020 || y > 2100) return;
    emit(
      SalaryExpensesState(
        year: y,
        month: m,
        netPayable: 0,
        currency: state.currency,
        busy: true,
        hidden: state.hidden,
        filter: state.year == y && state.month == m
            ? state.filter
            : const BudgetFilter(),
      ),
    );
    try {
      if (payday != null) {
        final fresh = await snapshot(focus ?? paydayAt(y, m, payday!));
        if (!isClosed) emit(fresh.copyWith(filter: state.filter));
        return;
      }
      final (b, s, i) = await (
        repository.list(workspaceId, y, m),
        repository.salary(workspaceId, y, m),
        repository.overview(workspaceId, y, m),
      ).wait;
      if (!isClosed) {
        emit(
          state.copyWith(
            items: b.items,
            salary: s,
            info: i,
            loading: false,
            busy: false,
            ready: true,
          ),
        );
      }
    } catch (e) {
      failure(e);
    }
  }

  @override
  void failure(Object e) {
    if (!isClosed) {
      emit(
        state.copyWith(
          loading: false,
          busy: false,
          error: ApiErrorParser.parse(e).message,
        ),
      );
    }
  }
}

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/salary_expenses_repository.dart';
import 'salary_expenses_state.dart';

mixin BudgetMutation on Cubit<SalaryExpensesState> {
  SalaryExpensesRepository get repository;
  String get workspaceId;
  void failure(Object e);
  Future<void> reloadCycle();
  Future<bool> mutate(
    Future<dynamic> Function() action, {
    bool sync = false,
  }) async {
    if (isClosed || state.busy || !state.ready) return false;
    emit(state.copyWith(busy: true));
    try {
      await action();
    } catch (e) {
      failure(e);
      return false;
    }
    if (isClosed) return true;
    if (sync || state.cycle != null) {
      try {
        if (state.cycle != null) {
          await reloadCycle();
          return true;
        }
        final (b, i) = await (
          repository.list(workspaceId, state.year, state.month),
          repository.overview(workspaceId, state.year, state.month),
        ).wait;
        if (!isClosed) {
          emit(
            state.copyWith(
              items: b.items,
              info: i,
              busy: false,
              notice: state.notice,
            ),
          );
        }
      } catch (e) {
        if (!isClosed) {
          emit(
            state.copyWith(
              ready: false,
              loading: false,
              busy: false,
              error: 'Saved. Refresh to view changes.',
            ),
          );
        }
      }
    } else if (!isClosed) {
      emit(state.copyWith(busy: false, notice: state.notice));
    }
    return true;
  }
}

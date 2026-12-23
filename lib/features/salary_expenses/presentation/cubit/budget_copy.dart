import 'salary_expenses_cubit_base.dart';

mixin BudgetCopy on SalaryExpensesCubitBase {
  Future<void> copyPreviousMonth([List<String>? ids]) async {
    await mutate(() async {
      final copied = await repository.copyPrevious(
        workspaceId,
        state.year,
        state.month,
        ids: ids,
      );
      if (!isClosed) {
        emit(
          state.copyWith(
            items: [...copied, ...state.items],
            notice: copied.isEmpty
                ? 'No new expenses'
                : 'Copied previous month expenses',
          ),
        );
      }
    }, sync: true);
  }
}

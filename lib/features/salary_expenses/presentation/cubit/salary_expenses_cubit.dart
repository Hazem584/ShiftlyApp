import '../../domain/salary_expense.dart';
import '../../domain/salary_expense_category.dart';
import 'salary_expenses_cubit_base.dart';

export 'salary_expenses_state.dart';

class SalaryExpensesCubit extends SalaryExpensesCubitBase {
  SalaryExpensesCubit({
    required super.repository,
    required super.workspaceId,
    required super.year,
    required super.month,
    required super.netPayable,
    required super.currency,
  });

  Future<void> load() => mutate(() async {
    emit(state.copyWith(loading: true));
    final b = await repository.list(workspaceId, state.year, state.month);
    if (!isClosed) {
      emit(state.copyWith(items: b.items, loading: false, busy: false));
    }
  });

  Future<void> changeMonth(int delta) async {
    final dt = DateTime(state.year, state.month + delta, 1);
    emit(state.copyWith(year: dt.year, month: dt.month, clearCategory: true));
    await load();
  }

  void setCategoryFilter(SalaryExpenseCategory? c) => emit(
    c == null
        ? state.copyWith(clearCategory: true)
        : state.copyWith(categoryFilter: c),
  );

  Future<void> add({
    required String title,
    required double amount,
    required SalaryExpenseCategory category,
    String? note,
    bool isPaid = false,
  }) => mutate(() async {
    final c = await repository.create(
      workspaceId: workspaceId,
      year: state.year,
      month: state.month,
      title: title,
      amount: amount,
      category: category,
      note: note,
      isPaid: isPaid,
    );
    emit(state.copyWith(items: [c, ...state.items], busy: false));
  });

  Future<void> edit(
    String id, {
    String? title,
    double? amount,
    SalaryExpenseCategory? category,
    String? note,
    bool? isPaid,
  }) => mutate(() async {
    final u = await repository.update(
      id,
      title: title,
      amount: amount,
      category: category,
      note: note,
      isPaid: isPaid,
    );
    final next = [for (final i in state.items) i.id == id ? u : i];
    emit(state.copyWith(items: next, busy: false));
  });

  Future<void> togglePaid(SalaryExpense e) => edit(e.id, isPaid: !e.isPaid);

  Future<void> remove(String id) => mutate(() async {
    await repository.remove(id);
    final next = state.items.where((i) => i.id != id).toList();
    emit(state.copyWith(items: next, busy: false));
  });

  Future<void> copyPreviousMonth() => mutate(() async {
    final copied = await repository.copyPrevious(
      workspaceId,
      state.year,
      state.month,
    );
    final msg = copied.isEmpty
        ? 'No expenses in previous month'
        : 'Copied previous month expenses';
    emit(
      state.copyWith(
        items: [...copied, ...state.items],
        busy: false,
        notice: msg,
      ),
    );
  });
}

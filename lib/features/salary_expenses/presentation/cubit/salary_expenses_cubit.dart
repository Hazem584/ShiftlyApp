import '../../domain/budget_info.dart';
import '../../domain/salary_expense.dart';
import '../../domain/salary_expense_category.dart';
import 'budget_copy.dart';
import 'budget_filter.dart';
import 'salary_expenses_cubit_base.dart';

export 'salary_expenses_state.dart';

class SalaryExpensesCubit extends SalaryExpensesCubitBase with BudgetCopy {
  SalaryExpensesCubit({
    required super.repository,
    required super.workspaceId,
    required super.year,
    required super.month,
    required super.netPayable,
    required super.currency,
  });
  void filter(BudgetFilter f) => emit(state.copyWith(filter: f));
  void setCategoryFilter(SalaryExpenseCategory? c) =>
      filter(state.filter.withCategory(c));
  void hide() => emit(state.copyWith(hidden: !state.hidden));
  Future<bool> add({
    required String title,
    required double amount,
    required SalaryExpenseCategory category,
    String? note,
    bool isPaid = false,
    Json extra = const {},
  }) => mutate(
    () async {
      final c = await repository.create(
        workspaceId: workspaceId,
        year: state.year,
        month: state.month,
        title: title,
        amount: amount,
        category: category,
        note: note,
        isPaid: isPaid,
        extra: extra,
      );
      if (!isClosed) {
        emit(
          state.copyWith(
            items: [c, ...state.items],
            filter: const BudgetFilter(),
          ),
        );
      }
    },
    sync:
        extra['dueOn'] != null ||
        extra['frequency'] != null ||
        extra['goalId'] != null ||
        extra['customCategory'] != null,
  );
  Future<bool> edit(
    String id, {
    String? title,
    double? amount,
    SalaryExpenseCategory? category,
    String? note,
    bool? isPaid,
    Json extra = const {},
  }) => mutate(
    () async {
      final u = await repository.update(
        id,
        title: title,
        amount: amount,
        category: category,
        note: note,
        isPaid: isPaid,
        extra: extra,
      );
      if (!isClosed) {
        emit(
          state.copyWith(
            items: [for (final i in state.items) i.id == id ? u : i],
          ),
        );
      }
    },
    sync:
        extra.isNotEmpty ||
        state.items.any(
          (e) =>
              e.id == id &&
              (e.dueOn != null || e.goalId != null || e.seriesId != null),
        ),
  );
  Future<bool> togglePaid(SalaryExpense e) => edit(e.id, isPaid: !e.isPaid);
  Future<bool> remove(String id) =>
      mutate(() => repository.remove(id), sync: true);
  Future<bool> stop(String id) => mutate(() => repository.stop(id), sync: true);
  Future<bool> goal(Json? data, String? id) =>
      mutate(() => repository.goal(workspaceId, data, id), sync: true);
}

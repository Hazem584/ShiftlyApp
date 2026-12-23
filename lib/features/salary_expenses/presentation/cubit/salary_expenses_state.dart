import '../../domain/salary_expense.dart';
import '../../domain/salary_expense_category.dart';

class SalaryExpensesState {
  const SalaryExpensesState({
    required this.year,
    required this.month,
    required this.netPayable,
    required this.currency,
    this.items = const [],
    this.categoryFilter,
    this.loading = true,
    this.busy = false,
    this.error,
    this.notice,
  });

  final int year;
  final int month;
  final double netPayable;
  final String currency;
  final List<SalaryExpense> items;
  final SalaryExpenseCategory? categoryFilter;
  final bool loading;
  final bool busy;
  final String? error;
  final String? notice;

  double get totalExpenses => items.fold(0.0, (sum, e) => sum + e.amount);
  double get paidExpenses =>
      items.where((e) => e.isPaid).fold(0.0, (sum, e) => sum + e.amount);
  double get plannedExpenses => totalExpenses - paidExpenses;
  double get remaining => netPayable - totalExpenses;
  double get spentRatio => netPayable <= 0
      ? (totalExpenses > 0 ? 1.0 : 0.0)
      : (totalExpenses / netPayable).clamp(0.0, 1.0);
  bool get isOverBudget => remaining < 0;
  List<SalaryExpense> get visibleItems => categoryFilter == null
      ? items
      : items
            .where((e) => e.category == categoryFilter)
            .toList(growable: false);

  SalaryExpensesState copyWith({
    int? year,
    int? month,
    List<SalaryExpense>? items,
    SalaryExpenseCategory? categoryFilter,
    bool clearCategory = false,
    bool? loading,
    bool? busy,
    String? error,
    bool clearError = false,
    String? notice,
    bool clearNotice = false,
  }) => SalaryExpensesState(
    year: year ?? this.year,
    month: month ?? this.month,
    netPayable: netPayable,
    currency: currency,
    items: items ?? this.items,
    categoryFilter: clearCategory
        ? null
        : (categoryFilter ?? this.categoryFilter),
    loading: loading ?? this.loading,
    busy: busy ?? this.busy,
    error: clearError ? null : (error ?? this.error),
    notice: clearNotice ? null : (notice ?? this.notice),
  );
}

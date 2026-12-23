import '../../domain/budget_info.dart';
import '../../domain/budget_math.dart';
import '../../domain/salary_expense.dart';
import '../../domain/salary_expense_category.dart';
import 'budget_filter.dart';

class SalaryExpensesState {
  const SalaryExpensesState({
    required this.year,
    required this.month,
    required this.netPayable,
    required this.currency,
    this.closed = false,
    this.info = const BudgetInfo(),
    this.items = const [],
    this.filter = const BudgetFilter(),
    this.loading = true,
    this.busy = false,
    this.error,
    this.notice,
    this.ready = false,
    this.hidden = false,
  });
  final int year, month;
  final double netPayable;
  final String currency;
  final List<SalaryExpense> items;
  final BudgetInfo info;
  final BudgetFilter filter;
  final bool loading, busy, ready, closed, hidden;
  final String? error, notice;
  SalaryExpenseCategory? get categoryFilter => filter.category;
  double sum(Iterable<SalaryExpense> rows) =>
      rows.fold<int>(0, (v, e) => v + cents(e.amount)) / 100;
  double get totalExpenses => sum(items);
  double get paidExpenses => sum(items.where((e) => e.isPaid));
  double get plannedExpenses => sum(items.where((e) => !e.isPaid));
  double get remaining => (cents(netPayable) - cents(totalExpenses)) / 100;
  double get spentRatio => netPayable <= 0
      ? (totalExpenses > 0 ? 1 : 0)
      : (totalExpenses / netPayable).clamp(0.0, 1.0);
  bool get isOverBudget => remaining < 0;
  List<SalaryExpense> get visibleItems => filter.apply(items);
  String money(num v) => hidden ? '••••' : '${v.toStringAsFixed(2)} $currency';
  SalaryExpensesState copyWith({
    List<SalaryExpense>? items,
    BudgetInfo? info,
    BudgetSalary? salary,
    BudgetFilter? filter,
    bool? loading,
    bool? busy,
    bool? ready,
    bool? hidden,
    String? error,
    String? notice,
  }) => SalaryExpensesState(
    year: year,
    month: month,
    netPayable: salary?.amount ?? netPayable,
    currency: salary?.currency ?? currency,
    closed: salary?.closed ?? closed,
    items: items ?? this.items,
    info: info ?? this.info,
    filter: filter ?? this.filter,
    loading: loading ?? this.loading,
    busy: busy ?? this.busy,
    ready: ready ?? this.ready,
    hidden: hidden ?? this.hidden,
    error: error,
    notice: notice,
  );
}

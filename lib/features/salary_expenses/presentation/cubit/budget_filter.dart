import '../../domain/salary_expense.dart';
import '../../domain/salary_expense_category.dart';

class BudgetFilter {
  const BudgetFilter({
    this.category,
    this.paid,
    this.text = '',
    this.order = 'Newest',
    this.label,
  });
  final SalaryExpenseCategory? category;
  final bool? paid;
  final String text, order;
  final String? label;
  BudgetFilter withCategory(SalaryExpenseCategory? c) => BudgetFilter(
    category: c,
    paid: paid,
    text: text,
    order: order,
    label: label,
  );
  List<SalaryExpense> apply(List<SalaryExpense> rows) {
    final result = rows
        .where(
          (e) =>
              (category == null || category == e.category) &&
              (paid == null || paid == e.isPaid) &&
              (label == null || label == e.customCategory) &&
              e.title.toLowerCase().contains(text.trim().toLowerCase()),
        )
        .toList();
    result.sort((a, b) {
      final diff = order == 'Highest' || order == 'Lowest'
          ? b.amount.compareTo(a.amount)
          : (b.spentOn?.millisecondsSinceEpoch ?? 0).compareTo(
              a.spentOn?.millisecondsSinceEpoch ?? 0,
            );
      return order == 'Lowest' || order == 'Oldest' ? -diff : diff;
    });
    return result;
  }
}

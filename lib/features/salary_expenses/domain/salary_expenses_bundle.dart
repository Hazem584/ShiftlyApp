import 'salary_expense.dart';

class SalaryExpensesBundle {
  const SalaryExpensesBundle({
    required this.items,
    required this.totalExpenses,
    required this.paidExpenses,
    required this.plannedExpenses,
  });

  final List<SalaryExpense> items;
  final double totalExpenses;
  final double paidExpenses;
  final double plannedExpenses;

  factory SalaryExpensesBundle.fromJson(Map<String, dynamic> json) {
    final raw = json['items'] as List<dynamic>? ?? const [];
    return SalaryExpensesBundle(
      items: raw
          .map((e) => SalaryExpense.fromJson(e as Map<String, dynamic>))
          .toList(growable: false),
      totalExpenses: (json['totalExpenses'] as num?)?.toDouble() ?? 0,
      paidExpenses: (json['paidExpenses'] as num?)?.toDouble() ?? 0,
      plannedExpenses: (json['plannedExpenses'] as num?)?.toDouble() ?? 0,
    );
  }
}

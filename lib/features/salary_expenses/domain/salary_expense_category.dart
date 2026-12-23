enum SalaryExpenseCategory {
  housing('HOUSING', 'Housing'),
  bills('BILLS', 'Bills'),
  transport('TRANSPORT', 'Transport'),
  food('FOOD', 'Food'),
  obligations('OBLIGATIONS', 'Obligations'),
  savings('SAVINGS', 'Savings'),
  other('OTHER', 'Other');

  const SalaryExpenseCategory(this.apiValue, this.label);
  final String apiValue;
  final String label;

  static SalaryExpenseCategory fromApi(String? value) =>
      SalaryExpenseCategory.values.firstWhere(
        (c) => c.apiValue == value,
        orElse: () => SalaryExpenseCategory.other,
      );
}

import 'salary_expense_category.dart';

class SalaryExpense {
  const SalaryExpense({
    required this.id,
    required this.workspaceId,
    required this.year,
    required this.month,
    required this.title,
    required this.amount,
    required this.category,
    this.note,
    this.isPaid = false,
    this.spentOn,
    this.fundingMonth,
    this.dueOn,
    this.customCategory,
    this.seriesId,
    this.position,
    this.occurrences,
    this.frequency,
    this.goalId,
    this.copiedFrom,
  });

  final String id;
  final String workspaceId;
  final int year;
  final int month;
  final String title;
  final double amount;
  final SalaryExpenseCategory category;
  final String? note, fundingMonth;
  final bool isPaid;
  final DateTime? spentOn, dueOn;
  final String? customCategory, seriesId, frequency, goalId, copiedFrom;
  final int? position, occurrences;

  factory SalaryExpense.fromJson(Map<String, dynamic> json) => SalaryExpense(
    id: json['id']?.toString() ?? '',
    workspaceId: json['workspaceId']?.toString() ?? '',
    year: (json['year'] as num?)?.toInt() ?? 2026,
    month: (json['month'] as num?)?.toInt() ?? 1,
    title: json['title']?.toString() ?? '',
    amount: (json['amount'] as num?)?.toDouble() ?? 0,
    category: SalaryExpenseCategory.fromApi(json['category']?.toString()),
    note: json['note']?.toString(),
    isPaid: json['isPaid'] == true,
    fundingMonth: json["fundingMonth"],
    spentOn: DateTime.tryParse(json['spentOn']?.toString() ?? ''),
    dueOn: DateTime.tryParse(json['dueOn']?.toString() ?? ''),
    customCategory: json['customCategory'],
    seriesId: json['seriesId'],
    position: json['position'],
    occurrences: json['occurrences'],
    frequency: json['frequency'],
    goalId: json['goalId'],
    copiedFrom: json['copiedFrom'],
  );

  SalaryExpense copyWith({
    String? title,
    double? amount,
    SalaryExpenseCategory? category,
    String? note,
    bool? isPaid,
  }) => SalaryExpense(
    id: id,
    workspaceId: workspaceId,
    year: year,
    month: month,
    title: title ?? this.title,
    amount: amount ?? this.amount,
    category: category ?? this.category,
    note: note ?? this.note,
    isPaid: isPaid ?? this.isPaid,
    spentOn: spentOn,
    fundingMonth: fundingMonth,
    dueOn: dueOn,
    customCategory: customCategory,
    seriesId: seriesId,
    position: position,
    occurrences: occurrences,
    frequency: frequency,
    goalId: goalId,
    copiedFrom: copiedFrom,
  );
}

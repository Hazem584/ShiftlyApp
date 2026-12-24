import '../../domain/budget_math.dart';
import '../../domain/pay_cycle.dart';
import '../../domain/salary_expense.dart';
import '../../domain/salary_expense_category.dart';
import '../cubit/salary_expenses_cubit.dart';

class BudgetDraft {
  BudgetDraft(this.c, this.initial) {
    final s = c.state, e = initial, now = c.today;
    funding = e?.fundingMonth;
    date =
        e?.spentOn ??
        (s.cycle?.contains(now) == true ? now : s.cycle?.start) ??
        DateTime(
          s.year,
          s.month,
          now.year == s.year && now.month == s.month ? now.day : 1,
        );
    due = e?.dueOn;
    title = e?.title ?? '';
    note = e?.note ?? '';
    amount = e?.amount.toStringAsFixed(2) ?? '';
    paid = e?.isPaid ?? false;
    category = e?.category ?? SalaryExpenseCategory.other;
    custom = e?.customCategory ?? '';
    goal = e?.goalId;
  }
  final SalaryExpensesCubit c;
  final SalaryExpense? initial;
  late DateTime date;
  DateTime? due, end;
  late String title, note, amount, custom;
  late bool paid;
  bool following = false;
  late SalaryExpenseCategory category;
  String? goal, frequency;
  String? funding;
  bool ongoing = false;
  DateTime get target => funding?.length == 10
      ? DateTime.parse("${funding}T00:00:00Z")
      : funding != null
      ? paydayAt(
          int.parse(funding!.substring(0, 4)),
          int.parse(funding!.substring(5)),
          c.payday!,
        )
      : c.period(date);
  String count = '12';
  int get length {
    if (end != null) return occurrenceCount(date, end!, frequency!);
    if (!RegExp(r'^[0-9٠-٩۰-۹]+$').hasMatch(count.trim())) return 0;
    return parseMoney(count)?.toInt() ?? 0;
  }

  Future<bool> save() {
    final extra = {
      'spentOn': isoDay(date),
      if (c.payday != null) 'fundingMonth': funding,
      'dueOn': due == null ? null : isoDay(due!),
      'customCategory':
          category == SalaryExpenseCategory.other && custom.trim().isNotEmpty
          ? custom.trim()
          : null,
      'goalId': category == SalaryExpenseCategory.savings ? goal : null,
      if (frequency != null) ...{
        'frequency': frequency,
        if (ongoing) 'ongoing': true else 'occurrences': length,
      },
      if (initial != null) 'following': following,
    };
    final value = parseMoney(amount)!;
    if (initial == null) {
      return c.add(
        title: title.trim(),
        amount: value,
        category: category,
        note: note.trim(),
        isPaid: paid,
        extra: extra,
      );
    }
    return c.edit(
      initial!.id,
      title: title.trim(),
      amount: value,
      category: category,
      note: note.trim(),
      isPaid: paid,
      extra: extra,
    );
  }
}

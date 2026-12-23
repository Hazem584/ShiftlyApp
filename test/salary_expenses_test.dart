import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/features/salary_expenses/domain/salary_expense.dart';
import 'package:shiftly/features/salary_expenses/domain/salary_expense_category.dart';
import 'package:shiftly/features/salary_expenses/domain/salary_expenses_bundle.dart';
import 'package:shiftly/features/salary_expenses/domain/salary_expenses_repository.dart';
import 'package:shiftly/features/salary_expenses/presentation/cubit/salary_expenses_cubit.dart';
import 'package:shiftly/features/salary_expenses/presentation/screens/salary_expenses_screen.dart';

class _FakeRepo implements SalaryExpensesRepository {
  final List<SalaryExpense> store = [];
  int _seq = 1;

  @override
  Future<SalaryExpensesBundle> list(String ws, int year, int month) async {
    final items = store.where((e) => e.year == year && e.month == month).toList();
    final total = items.fold(0.0, (s, e) => s + e.amount);
    final paid = items.where((e) => e.isPaid).fold(0.0, (s, e) => s + e.amount);
    return SalaryExpensesBundle(
      items: items,
      totalExpenses: total,
      paidExpenses: paid,
      plannedExpenses: total - paid,
    );
  }

  @override
  Future<SalaryExpense> create({
    required String workspaceId,
    required int year,
    required int month,
    required String title,
    required double amount,
    required SalaryExpenseCategory category,
    String? note,
    bool isPaid = false,
  }) async {
    final item = SalaryExpense(
      id: 'exp-${_seq++}',
      workspaceId: workspaceId,
      year: year,
      month: month,
      title: title,
      amount: amount,
      category: category,
      note: note,
      isPaid: isPaid,
    );
    store.add(item);
    return item;
  }

  @override
  Future<SalaryExpense> update(
    String id, {
    String? title,
    double? amount,
    SalaryExpenseCategory? category,
    String? note,
    bool? isPaid,
  }) async {
    final idx = store.indexWhere((e) => e.id == id);
    final updated = store[idx].copyWith(
      title: title,
      amount: amount,
      category: category,
      note: note,
      isPaid: isPaid,
    );
    store[idx] = updated;
    return updated;
  }

  @override
  Future<void> remove(String id) async {
    store.removeWhere((e) => e.id == id);
  }

  @override
  Future<List<SalaryExpense>> copyPrevious(String ws, int year, int month) async {
    final prev = DateTime(year, month - 1, 1);
    final source = store
        .where((e) => e.year == prev.year && e.month == prev.month)
        .toList();
    return [
      for (final s in source)
        await create(
          workspaceId: ws,
          year: year,
          month: month,
          title: s.title,
          amount: s.amount,
          category: s.category,
          note: s.note,
          isPaid: false,
        ),
    ];
  }
}

void main() {
  test('cubit tracks remaining budget, categories, paid status, and copy previous', () async {
    final repo = _FakeRepo();
    await repo.create(
      workspaceId: 'ws',
      year: 2026,
      month: 11,
      title: 'Rent',
      amount: 2000,
      category: SalaryExpenseCategory.housing,
      isPaid: true,
    );
    final cubit = SalaryExpensesCubit(
      repository: repo,
      workspaceId: 'ws',
      year: 2026,
      month: 12,
      netPayable: 8000,
      currency: 'EGP',
    );
    addTearDown(cubit.close);

    await cubit.load();
    expect(cubit.state.remaining, 8000);

    await cubit.add(title: 'Transport', amount: 500, category: SalaryExpenseCategory.transport);
    await cubit.add(title: 'Food', amount: 500, category: SalaryExpenseCategory.food);
    expect(cubit.state.totalExpenses, 1000);
    expect(cubit.state.remaining, 7000);

    cubit.setCategoryFilter(SalaryExpenseCategory.food);
    expect(cubit.state.visibleItems.map((e) => e.title), ['Food']);
    cubit.setCategoryFilter(null);

    await cubit.togglePaid(cubit.state.items.first);
    expect(cubit.state.paidExpenses, 500);

    await cubit.copyPreviousMonth();
    expect(cubit.state.totalExpenses, 3000);
    expect(cubit.state.remaining, 5000);
    expect(cubit.state.items.firstWhere((e) => e.title == 'Rent').isPaid, isFalse);

    await cubit.remove(cubit.state.items.first.id);
    expect(cubit.state.items.length, 2);
  });

  testWidgets('SalaryExpensesScreen shows net payable, remaining, privacy note, and adds expense', (tester) async {
    final repo = _FakeRepo();
    await tester.pumpWidget(
      MaterialApp(
        home: SalaryExpensesScreen(
          repository: repo,
          workspaceId: 'ws',
          year: 2026,
          month: 12,
          netPayable: 8000,
          currency: 'EGP',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('8000.00 EGP'), findsWidgets);
    expect(find.textContaining('hidden from managers'), findsOneWidget);

    await tester.tap(find.byKey(const Key('salary-expense-add-fab')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('salary-expense-title-input')), 'Internet');
    await tester.enterText(find.byKey(const Key('salary-expense-amount-input')), '500');
    await tester.tap(find.byKey(const Key('salary-expense-save-btn')));
    await tester.pumpAndSettle();

    expect(find.text('Internet'), findsOneWidget);
    expect(find.text('7500.00 EGP'), findsOneWidget);
  });
}

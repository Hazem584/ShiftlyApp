import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/salary_expenses/domain/budget_info.dart';
import 'package:shiftly/features/salary_expenses/domain/budget_math.dart';
import 'package:shiftly/features/salary_expenses/domain/salary_expense.dart';
import 'package:shiftly/features/salary_expenses/domain/salary_expense_category.dart';
import 'package:shiftly/features/salary_expenses/domain/salary_expenses_bundle.dart';
import 'package:shiftly/features/salary_expenses/domain/salary_expenses_repository.dart';
import 'package:shiftly/features/salary_expenses/presentation/budget_guard.dart';
import 'package:shiftly/features/salary_expenses/presentation/budget_preferences.dart';
import 'package:shiftly/features/salary_expenses/presentation/cubit/budget_filter.dart';
import 'package:shiftly/features/salary_expenses/presentation/cubit/salary_expenses_cubit.dart';
import 'package:shiftly/features/salary_expenses/presentation/screens/salary_expenses_screen.dart';

class _FakeRepo implements SalaryExpensesRepository {
  final List<SalaryExpense> store = [];
  int _seq = 1;
  bool fail = false;
  @override
  Future<BudgetSalary> salary(String ws, int year, int month) async => (
    amount: month == 11 ? 6500.0 : 8000.0,
    currency: 'EGP',
    closed: month == 11,
  );
  @override
  Future<BudgetInfo> overview(String ws, int year, int month) async =>
      const BudgetInfo();
  @override
  Future<void> goal(String ws, Json? data, String? id) async {}
  @override
  Future<void> stop(String id) async {}

  @override
  Future<SalaryExpensesBundle> list(String ws, int year, int month) async {
    if (fail) throw Exception();
    final items = store
        .where((e) => e.year == year && e.month == month)
        .toList();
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
    Json extra = const {},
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
    Json extra = const {},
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
  Future<List<SalaryExpense>> copyPrevious(
    String ws,
    int year,
    int month, {
    List<String>? ids,
  }) async {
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
  test('reminder slots are stable and isolated across workspaces', () {
    const a = BudgetPreferences('user-A.w1', 'UTC'),
        b = BudgetPreferences('user-A.w2', 'UTC');
    expect(a.alarmBase, const BudgetPreferences('user-A.w1', 'UTC').alarmBase);
    expect((a.alarmBase - b.alarmBase).abs(), greaterThan(20));
  });
  test('Arabic budget translations load without conflicting keys', () {
    const ar = AppLocalizations(Locale('ar'));
    expect(ar.text('My budget'), 'ميزانيتي');
    expect(ar.text('End date'), isNot('End date'));
  });
  testWidgets('small budget screen masks amounts and covers the inactive app', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    const prefs = BudgetPreferences('test', 'UTC');
    final repo = _FakeRepo();
    await repo.create(
      workspaceId: 'w',
      year: 2026,
      month: 12,
      title: 'Phone',
      amount: 99999999.99,
      category: SalaryExpenseCategory.food,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: BudgetGuard(
          prefs,
          SalaryExpensesScreen(
            repository: repo,
            workspaceId: 'w',
            year: 2026,
            month: 12,
            currency: 'EGP',
            netPayable: 8000,
            settings: prefs,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Hide amounts'));
    await tester.pumpAndSettle();
    expect(find.textContaining('EGP'), findsNothing);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    expect(find.byIcon(Icons.lock), findsOneWidget);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Hide amounts'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Phone'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Phone'), findsOneWidget);
  });
  test('search, status and ordering do not change totals', () async {
    final repo = _FakeRepo();
    for (final value in [20.0, 30.0, 10.0]) {
      await repo.create(
        workspaceId: 'w',
        year: 2026,
        month: 12,
        title: 'Travel',
        amount: value,
        category: SalaryExpenseCategory.transport,
        isPaid: value != 20,
      );
    }
    final state = SalaryExpensesState(
      year: 2026,
      month: 12,
      netPayable: 100,
      currency: 'EGP',
      items: repo.store,
      filter: const BudgetFilter(text: 'tra', paid: true, order: 'Lowest'),
    );
    expect(state.visibleItems.map((e) => e.amount), [10, 30]);
    expect(state.remaining, 40);
  });
  test('Arabic currency, month end and pay cycle', () {
    expect(parseMoney('١٢٫٣٤'), 12.34);
    expect(parseMoney('1.001'), isNull);
    expect(parseMoney('NaN'), isNull);
    expect(daysLeft(DateTime(2028, 2, 27), 31), 2);
    expect(
      occurrenceCount(DateTime(2028, 1, 31), DateTime(2028, 2, 29), 'monthly'),
      2,
    );
  });
  test(
    'monthly payroll and failed transitions cannot reuse old rows',
    () async {
      final repo = _FakeRepo();
      final c = SalaryExpensesCubit(
        repository: repo,
        workspaceId: 'w',
        year: 2026,
        month: 12,
        netPayable: 8000,
        currency: 'EGP',
      );
      addTearDown(c.close);
      await c.load();
      await c.changeMonth(-1);
      expect(c.state.netPayable, 6500);
      await c.add(title: 'A', amount: .1, category: SalaryExpenseCategory.food);
      await c.add(title: 'B', amount: .2, category: SalaryExpenseCategory.food);
      expect(c.state.totalExpenses, .3);
      repo.fail = true;
      await c.changeMonth(1);
      expect(c.state.items, isEmpty);
      expect(c.state.loading, isFalse);
      expect(c.state.error, isNotNull);
      repo.fail = false;
      await c.load();
      expect(c.state.netPayable, 8000);
    },
  );
  test(
    'cubit tracks remaining budget, categories, paid status, and copy previous',
    () async {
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

      await cubit.add(
        title: 'Transport',
        amount: 500,
        category: SalaryExpenseCategory.transport,
      );
      await cubit.add(
        title: 'Food',
        amount: 500,
        category: SalaryExpenseCategory.food,
      );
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
      expect(
        cubit.state.items.firstWhere((e) => e.title == 'Rent').isPaid,
        isFalse,
      );

      await cubit.remove(cubit.state.items.first.id);
      expect(cubit.state.items.length, 2);
    },
  );

  testWidgets(
    'SalaryExpensesScreen shows net payable, remaining, privacy note, and adds expense',
    (tester) async {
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
      await tester.enterText(
        find.byKey(const Key('salary-expense-title-input')),
        'Internet',
      );
      await tester.enterText(
        find.byKey(const Key('salary-expense-amount-input')),
        '500',
      );
      await tester.tap(find.byKey(const Key('salary-expense-save-btn')));
      await tester.pumpAndSettle();

      expect(find.text('7500.00 EGP'), findsWidgets);
      await tester.scrollUntilVisible(
        find.text('Internet'),
        220,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Internet'), findsOneWidget);
    },
  );
}

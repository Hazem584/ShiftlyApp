import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/salary_expenses/data/api_salary_expenses_repository.dart';
import 'package:shiftly/features/salary_expenses/domain/budget_info.dart';
import 'package:shiftly/features/salary_expenses/domain/pay_cycle.dart';
import 'package:shiftly/features/salary_expenses/domain/salary_expense.dart';
import 'package:shiftly/features/salary_expenses/presentation/cubit/salary_expenses_cubit.dart';
import 'package:shiftly/features/salary_expenses/presentation/screens/salary_expenses_body.dart';
import 'package:shiftly/features/salary_expenses/presentation/widgets/budget_draft.dart';
import 'package:shiftly/features/salary_expenses/presentation/widgets/salary_expense_form_sheet.dart';

void main() {
  late SalaryExpensesCubit c;
  final calls = <RequestOptions>[];
  double? receipt;
  bool fail = false;
  setUp(() {
    calls.clear();
    receipt = null;
    fail = false;
    final dio = Dio();
    addTearDown(() => dio.close());
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (r, h) {
          calls.add(r);
          if (fail) return h.reject(DioException(requestOptions: r));
          Json data = {};
          if (r.path.endsWith('/me')) {
            data = {
              'summary': {'netPayMonth': 8773, 'currency': 'EGP'},
              'payrollClosed': true,
            };
          }
          if (r.path.endsWith('/receipt')) receipt = r.data['received'];
          if (r.path.endsWith('/cycle')) {
            data = {
              'opening': 0,
              'received': receipt,
              'items': [
                {
                  'id': 'a',
                  'amount': 850,
                  'spentOn': '2027-01-09',
                  'title': 'Phone',
                },
                {
                  'id': 'b',
                  'amount': 1200,
                  'spentOn': '2027-01-07',
                  'title': 'ChatGPT',
                  'isPaid': receipt != null,
                },
              ],
            };
          }
          h.resolve(
            Response<Json>(requestOptions: r, data: data, statusCode: 200),
          );
        },
      ),
    );
    c = SalaryExpensesCubit(
      repository: ApiSalaryExpensesRepository(dio),
      workspaceId: 'w',
      year: 2026,
      month: 12,
      netPayable: 8773,
      currency: 'EGP',
    )..clock = () => DateTime.utc(2026, 12, 23);
    addTearDown(c.close);
  });
  test(
    'December pay funds January 7 and closed payroll does not confirm cash',
    () async {
      await c.configure(7);
      await c.changeMonth(1);
      final p = c.state.cycle!;
      expect(p.start, DateTime.utc(2027, 1, 7));
      expect(p.next, DateTime.utc(2027, 2, 7));
      expect(
        calls.lastWhere((r) => r.path.endsWith('/me')).queryParameters['date'],
        '2026-12-01',
      );
      expect(c.state.cash, 0);
      expect(c.state.remaining, 6723);
      expect(p.allowance(6723, p.start), isNull);
      expect(await c.record(0, 8773), isTrue);
      expect(c.state.cash, 7573);
      expect(c.state.cycle!.allowance(6723, c.today), isNull);
      expect(c.state.cycle!.allowance(6723, p.start), 216.87);
      fail = true;
      expect(await c.record(0, 8000), isFalse);
      expect(c.state.cash, 7573);
      expect(c.state.error, isNotNull);
    },
  );
  test(
    'future subscription posts its own month and explicit funding selection',
    () async {
      await c.configure(7);
      final d = BudgetDraft(c, null)
        ..title = 'ChatGPT'
        ..amount = '1200'
        ..frequency = 'monthly'
        ..ongoing = true
        ..date = DateTime.utc(2027, 1, 7);
      expect(d.target, DateTime.utc(2027, 1, 7));
      d.funding = '2026-12';
      expect(await d.save(), isTrue);
      final body = calls.singleWhere((r) => r.method == 'POST').data;
      expect(body['year'], 2027);
      expect(body['month'], 1);
      expect(body['ongoing'], true);
      expect(body['fundingMonth'], '2026-12');
    },
  );
  test(
    'clamps leap payday and reserves only the outstanding goal contribution',
    () {
      expect(cycleOf(DateTime.utc(2028, 3, 1), 31), DateTime.utc(2028, 2, 29));
      expect(
        goalReserve(
          [
            {'id': 'g', 'target': 1000, 'monthly': 250, 'saved': 100},
          ],
          [
            SalaryExpense.fromJson({
              'amount': 100,
              'goalId': 'g',
              'isPaid': true,
            }),
            SalaryExpense.fromJson({'amount': 50, 'goalId': 'g'}),
          ],
        ),
        100,
      );
    },
  );
  testWidgets(
    'date picker allows January from December and keeps the form usable with a keyboard',
    (t) async {
      await t.runAsync(() => c.configure(7));
      t.view.physicalSize = const Size(390, 840);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      await t.pumpWidget(
        MaterialApp(home: Scaffold(body: SalaryExpenseFormSheet(c))),
      );
      await t.pumpAndSettle();
      await t.ensureVisible(find.text('Expected payment date'));
      await t.pumpAndSettle();
      await t.tap(find.text('Expected payment date'));
      await t.pumpAndSettle();
      final picker = t.widget<CalendarDatePicker>(
        find.byType(CalendarDatePicker),
      );
      expect(picker.lastDate.isAfter(DateTime(2027, 1, 7)), isTrue);
      await t.tap(find.text('Cancel'));
      await t.pumpAndSettle();
      t.view.viewInsets = const FakeViewPadding(bottom: 280);
      addTearDown(t.view.resetViewInsets);
      await t.enterText(
        find.byKey(const Key('salary-expense-title-input')),
        'A long monthly subscription name ' * 3,
      );
      await t.pumpAndSettle();
      expect(
        find.byKey(const Key('salary-expense-save-btn')).hitTestable(),
        findsOneWidget,
      );
      expect(t.takeException(), isNull);
    },
  );
  for (final width in [360.0, 768.0, 1280.0]) {
    testWidgets('cycle view at $width hides daily allowance before receipt', (
      t,
    ) async {
      t.view.physicalSize = Size(width, 900);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      await t.runAsync(() async {
        await c.configure(7);
        await c.changeMonth(1);
      });
      final arabic = width != 768;
      await t.pumpWidget(
        MaterialApp(
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale(arabic ? 'ar' : 'en'),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          theme: arabic ? ThemeData.dark() : ThemeData.light(),
          home: Scaffold(
            body: Builder(
              builder: (ctx) => Directionality(
                textDirection: arabic ? TextDirection.rtl : TextDirection.ltr,
                child: Builder(
                  builder: (context) =>
                      buildSalaryExpensesBody(context, c, c.state, null),
                ),
              ),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(find.textContaining('6723.00'), findsWidgets);
      expect(
        find.text(arabic ? 'ميزانية الصرف اليومية' : 'Daily spending limit'),
        findsNothing,
      );
      expect(t.takeException(), isNull);
    });
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/payroll/domain/rate_simulation.dart';
import 'package:shiftly/features/payroll/presentation/book_csv.dart';
import 'package:shiftly/features/payroll/presentation/book_cubit.dart';
import 'package:shiftly/features/payroll/presentation/book_filters.dart';
import 'package:shiftly/features/payroll/presentation/book_panel.dart';
import 'package:shiftly/features/payroll/presentation/rule_editor.dart';
import 'package:shiftly/features/salary_expenses/domain/pay_cycle.dart';
import 'package:shiftly/features/salary_expenses/presentation/cubit/budget_schedule.dart';

class DemoPay implements BookRepository {
  bool fail = false;
  final rule = defaultRule('2026-12-24')
    ..addAll({'rate': 307.0, 'extra': 50.0, 'cadence': 'weekly'});
  int writes = 0;
  @override
  Future<List<PayData>> list(String ws, String date, {String? member}) async {
    if (fail) throw StateError('test');
    return [
      {
        'name': 'Omar',
        'memberId': 'm',
        'month': {'currency': 'EGP', 'netPayMonth': 9210},
        'earned': 307,
        'projected': 1842,
        'dates': {
          'start': '2026-12-18',
          'end': '2026-12-24',
          'payday': '2026-12-24',
        },
        'rule': rule,
        'status': 'Draft',
        'paid': 0,
        'days': [],
        'issues': [],
        'netPayMonth': 307,
        'basePayMonth': 307,
        'overtimePayMonth': 0,
      },
    ];
  }

  @override
  Future<PayData> read(
    String ws,
    String path, {
    PayData query = const {},
  }) async =>
      path == '/trend' ? {'2026-12': 0} : {'changes': [], 'templates': []};
  @override
  Future<void> write(String ws, String path, PayData data) async {
    writes++;
    if (fail) throw StateError('test');
  }
}

void main() {
  test('simulator keeps shift length and paid overtime independent', () {
    final repo = DemoPay();
    final sim = simulateRate(repo.rule);
    expect(sim.daily * 30, 9210);
    expect(sim.hourly, 38.375);
    expect(sim.extra, 50);
    expect(
      simulateRate({...repo.rule, 'unit': 'weekly', 'rate': 1500}).daily * 26,
      6500,
    );
    expect(csvCell('=1+2'), contains("'="));
  });
  test('weekly budget uses Thursday anchors and reserves monthly savings only once', () async {
    final schedule = BudgetSchedule(DemoPay(), 'w');
    await schedule.init(DateTime.utc(2026, 12, 23), 1);
    expect(schedule.span, 7);
    expect(
      schedule.anchor(DateTime.utc(2026, 12, 23)),
      DateTime.utc(2026, 12, 17),
    );
    expect(
      schedule.anchor(DateTime.utc(2027, 1, 1)),
      DateTime.utc(2026, 12, 31),
    );
    expect((await schedule.amount(DateTime.utc(2026, 12, 24))).amount, 1842);
    final total = [3, 10, 17, 24, 31]
        .map(
          (day) => goalReserve(
            [
              {'id': 's', 'monthly': 1200, 'saved': 0, 'target': 6000},
            ],
            [],
            span: 7,
            start: DateTime.utc(2026, 12, day),
          ),
        )
        .reduce((a, b) => a + b);
    expect(total, 1200);
  });
  test('filters, duplicate submission protection and error recovery', () async {
    final repo = DemoPay(), c = BookCubit(repo, 'w', 'Store', '2026-12-24');
    addTearDown(c.close);
    await c.load();
    expect(
      bookMatch(c.state.rows.single, {'unit': 'daily', 'cadence': 'weekly'}),
      isTrue,
    );
    expect(bookMatch(c.state.rows.single, {'unit': 'monthly'}), isFalse);
    await Future.wait([c.save('approve', {}), c.save('approve', {})]);
    expect(repo.writes, 1);
    repo.fail = true;
    expect(await c.save('approve', {}), isFalse);
    expect(c.state.error, isNotNull);
    expect(c.state.busy, isFalse);
    repo.fail = false;
    await c.load();
    expect(c.state.error, isNull);
  });
  for (final width in [360.0, 768.0, 1280.0]) {
    testWidgets('payroll list, overview and rate editor at $width', (t) async {
      t.view.physicalSize = Size(width, 800);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      final repo = DemoPay(), c = BookCubit(repo, 'w', 'Store', '2026-12-24');
      addTearDown(c.close);
      await c.load();
      Future<void> render(Widget body) async {
        await t.pumpWidget(
          MaterialApp(
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            locale: Locale(width == 768 ? 'en' : 'ar'),
            theme: width == 768 ? ThemeData.light() : ThemeData.dark(),
            home: Scaffold(
              body: BlocProvider.value(value: c, child: body),
            ),
          ),
        );
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
      }

      await render(const BookPanel(0));
      expect(find.textContaining('9210.00'), findsWidgets);
      await render(const BookPanel(1));
      expect(find.text('Omar'), findsOneWidget);
      await render(RuleEditor(repo, 'w', const ['m'], '2026-12-24'));
      expect(find.byType(Form), findsNWidgets(2));
      await t.enterText(find.byKey(const ValueKey('rate')), '307');
      await t.enterText(find.byKey(const ValueKey('extra')), '50');
      await t.pumpAndSettle();
      expect(find.text('10210.00'), findsOneWidget);
      t.view.viewInsets = const FakeViewPadding(bottom: 260);
      addTearDown(t.view.resetViewInsets);
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
    });
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/features/payroll/domain/pay_preview.dart';
import 'package:shiftly/features/payroll/domain/rate_simulation.dart';
import 'package:shiftly/features/payroll/presentation/rule_options.dart';

void main() {
  final rule = defaultRule('2026-12-24')
    ..addAll({'rate': 307.0, 'extra': 50.0});
  final sample = <String, dynamic>{
    'days': 30,
    'worked': 480,
    'extraDays': 20,
    'extraMinutes': 60,
    'deduct': 0,
  };
  test('preview uses per-day grace and complete blocks', () {
    expect(previewPay(rule, sample).net, 10210);
    final adjusted = {...rule, 'grace': 10, 'round': 15};
    expect(paidExtraMinutes(adjusted, 47), 30);
    expect(previewPay(adjusted, sample).extra, 750);
    expect(previewPay({...rule, 'overtime': 'none'}, sample).net, 9210);
    expect(
      previewPay({...rule, 'unit': 'monthly', 'rate': 9200}, sample).base,
      9200,
    );
    expect(
      previewPay(
        {...rule, 'unit': 'weekly', 'rate': 1500},
        {...sample, 'days': 26},
      ).base,
      6500,
    );
  });
  test('short shifts and pay thresholds', () {
    final r = {...rule, 'threshold': 360};
    expect(ordinaryPay(r, 300), 191.88);
    expect(ordinaryPay({...r, 'partial': 'half'}, 300), 153.5);
    expect(ordinaryPay({...r, 'partial': 'threshold'}, 300), 0);
    expect(ordinaryPay({...r, 'partial': 'threshold'}, 360), 307);
    expect(ordinaryPay({...r, 'partial': 'full'}, 300), 307);
    expect(previewPay(r, {...sample, 'worked': 300}).extra, 0);
  });
  testWidgets(
    'live preview updates from Arabic digits without changing the contract',
    (t) async {
      final s = {...sample};
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: StatefulBuilder(
                builder: (ctx, refresh) => Column(
                  children: ruleOptions(ctx, rule, s, () => refresh(() {})),
                ),
              ),
            ),
          ),
        ),
      );
      expect(find.text('10210.00'), findsOneWidget);
      final field = find.byKey(const ValueKey('deduct'));
      await t.ensureVisible(field);
      await t.enterText(field, '٢١٠');
      await t.pumpAndSettle();
      expect(find.text('10000.00'), findsOneWidget);
      expect(rule.containsKey('deduct'), isFalse);
      await t.enterText(field, '-1');
      await t.pumpAndSettle();
      expect(find.text('Invalid value'), findsOneWidget);
    },
  );
}

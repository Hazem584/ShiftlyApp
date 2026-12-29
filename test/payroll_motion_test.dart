import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/app/foreground_notice_cue.dart';
import 'package:shiftly/core/widgets/animated_band.dart';
import 'package:shiftly/core/widgets/payroll_bands.dart';
import 'package:shiftly/core/widgets/unread_badge.dart';
import 'package:shiftly/features/dashboard/domain/entities/employee_dashboard_summary.dart';
import 'package:shiftly/features/reports/domain/attendance_report.dart';
import 'package:shiftly/features/reports/presentation/widgets/payroll_summary.dart';
import 'package:shiftly/features/reports/presentation/widgets/payroll_totals.dart';

ReportEmployeeRow _row(String currency) => ReportEmployeeRow(
  const ReportEmployee('id', 'Employee'),
  const ReportMetrics(),
  monthly: EmployeeDashboardSummary(
    pendingLeaveRequests: 0,
    approvedLeaveRequests: 0,
    unreadNotifications: 0,
    currency: currency,
    basePayMonth: 80,
    overtimePayMonth: 15,
    bonusesMonth: 5,
    advancesMonth: 20,
    penaltiesMonth: 5,
    netPayMonth: 75,
  ),
);

void main() {
  testWidgets('report edges ease to the new period and respect RTL', (
    tester,
  ) async {
    Widget host(double share) => Directionality(
      textDirection: TextDirection.rtl,
      child: Center(
        child: AnimatedBand([(share, Colors.teal)], track: Colors.grey),
      ),
    );
    FractionallySizedBox edge() =>
        tester.widget(find.byType(FractionallySizedBox));
    await tester.pumpWidget(host(.25));
    await tester.pumpAndSettle();
    expect(edge().widthFactor, .25);
    expect(edge().alignment, AlignmentDirectional.centerStart);
    await tester.pumpWidget(host(.75));
    await tester.pump(const Duration(milliseconds: 100));
    expect(edge().widthFactor, allOf(greaterThan(.25), lessThan(.75)));
    await tester.pumpAndSettle();
    expect(edge().widthFactor, .75);
  });

  test('totals include advances only once and suppress mixed currencies', () {
    final totals = PayrollTotals([_row('EGP'), _row('EGP')]);
    expect(totals.net, 150);
    expect(totals.deductions, 50);
    expect(totals.advances, 40);
    expect(totals.unit, 'EGP');
    expect(PayrollTotals([]).available, isFalse);
    expect(PayrollTotals([_row('USD'), _row('EGP')]).available, isFalse);
  });

  for (final width in [320.0, 768.0, 1280.0]) {
    testWidgets(
      'RTL payroll at $width masks mixed currency and scales deductions',
      (tester) async {
        await tester.binding.setSurfaceSize(Size(width, 700));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        Widget host(List<ReportEmployeeRow> rows) => MaterialApp(
          theme: width == 768 ? ThemeData.light() : ThemeData.dark(),
          home: MediaQuery(
            data: const MediaQueryData(
              disableAnimations: true,
              viewInsets: EdgeInsets.only(bottom: 200),
              textScaler: TextScaler.linear(1.4),
            ),
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: Scaffold(
                body: SingleChildScrollView(child: PayrollSummary(rows: rows)),
              ),
            ),
          ),
        );
        await tester.pumpWidget(host([_row('EGP')]));
        expect(find.text('75.00'), findsOneWidget);
        final bands = tester
            .widgetList<AnimatedBand>(find.byType(AnimatedBand))
            .toList();
        expect(bands.first.segments.map((s) => s.$1), [.8, .15, .05]);
        expect(bands.last.segments.single.$1, .25);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(host([_row('EGP'), _row('USD')]));
        expect(find.byType(PayrollBands), findsNothing);
        expect(find.text('75.00'), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  }
  testWidgets('unread counter caps, updates and disappears when read', (
    tester,
  ) async {
    for (final count in [1, 100, 0]) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: UnreadBadge(count: count, child: const Icon(Icons.chat)),
          ),
        ),
      );
      await tester.pumpAndSettle();
      if (count == 0) {
        expect(find.byType(Badge), findsNothing);
      } else {
        expect(find.text(count == 1 ? '1' : '99+'), findsOneWidget);
      }
    }
  });

  testWidgets('foreground bell coalesces bursts and clears itself', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold()));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    final overlay = tester.state<OverlayState>(find.byType(Overlay));
    showForegroundNoticeCue(overlay);
    showForegroundNoticeCue(overlay);
    await tester.pump();
    expect(find.byIcon(Icons.notifications_active_outlined), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.notifications_active_outlined), findsNothing);
  });
}

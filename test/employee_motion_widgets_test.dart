import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/theme/app_theme.dart';
import 'package:shiftly/core/widgets/animated_number_text.dart';
import 'package:shiftly/core/widgets/animated_press_scale.dart';
import 'package:shiftly/core/widgets/live_pulse_dot.dart';
import 'package:shiftly/core/widgets/payroll_bands.dart';
import 'package:shiftly/features/dashboard/domain/entities/employee_dashboard_summary.dart';
import 'package:shiftly/features/employee_experience/presentation/employee_attendance_hero_badge.dart';
import 'package:shiftly/features/employee_experience/presentation/employee_my_payroll_hero.dart';
import 'package:shiftly/features/employee_experience/presentation/shift_progress_bar.dart';

Widget _host(Widget child, {bool disableAnimations = false}) => MaterialApp(
  theme: AppTheme.lightTheme(),
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: const [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  home: MediaQuery(
    data: MediaQueryData(disableAnimations: disableAnimations),
    child: Scaffold(body: Center(child: child)),
  ),
);

void main() {
  testWidgets('LivePulseDot settles cleanly without hanging pumpAndSettle', (
    tester,
  ) async {
    await tester.pumpWidget(_host(const LivePulseDot(color: Colors.green)));
    await tester.pumpAndSettle();
    expect(find.byType(LivePulseDot), findsOneWidget);
  });

  testWidgets('AnimatedNumberText finishes at the exact formatted value', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        AnimatedNumberText(
          value: 8050,
          format: (v) => '${v.toStringAsFixed(0)} EGP',
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('8050 EGP'), findsOneWidget);
  });

  testWidgets('AnimatedNumberText jumps immediately when animations disabled', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        AnimatedNumberText(value: 1200, format: (v) => v.toStringAsFixed(0)),
        disableAnimations: true,
      ),
    );
    await tester.pump();
    expect(find.text('1200'), findsOneWidget);
  });

  testWidgets('AnimatedPressScale forwards taps without blocking them', (
    tester,
  ) async {
    var tapped = false;
    await tester.pumpWidget(
      _host(
        AnimatedPressScale(
          child: FilledButton(
            onPressed: () => tapped = true,
            child: const Text('Tap me'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Tap me'));
    await tester.pumpAndSettle();
    expect(tapped, isTrue);
  });

  testWidgets(
    'EmployeeMyPayrollHero masks values and chart in the first frame',
    (tester) async {
      const summary = EmployeeDashboardSummary(
        pendingLeaveRequests: 0,
        approvedLeaveRequests: 0,
        unreadNotifications: 0,
        netPayMonth: 9000,
        basePayMonth: 10000,
        deductionsMonth: 1000,
      );
      await tester.pumpWidget(
        _host(
          EmployeeMyPayrollHero(
            summary: summary,
            money: (v) => '${v.toStringAsFixed(0)} EGP',
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('9000 EGP'), findsOneWidget);
      expect(find.byType(PayrollBands), findsOneWidget);

      await tester.pumpWidget(
        _host(
          EmployeeMyPayrollHero(
            summary: summary,
            money: (v) => '$v EGP',
            hidden: true,
          ),
        ),
      );
      expect(find.text('9000 EGP'), findsNothing);
      expect(find.byType(PayrollBands), findsNothing);
      expect(find.text('••••••'), findsOneWidget);
    },
  );

  testWidgets(
    'badge uses LivePulseDot when open and ShiftProgressBar settles',
    (tester) async {
      final start = DateTime.utc(2026, 12, 28, 8);
      await tester.pumpWidget(
        _host(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const EmployeeAttendanceHeroBadge(
                onBreak: false,
                isOpen: true,
                dark: true,
              ),
              ShiftProgressBar(
                scheduledStartAt: start,
                scheduledEndAt: start.add(const Duration(hours: 8)),
                now: start.add(const Duration(hours: 4)),
                isOpen: true,
                timezone: 'Africa/Cairo',
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(LivePulseDot), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
    },
  );
}

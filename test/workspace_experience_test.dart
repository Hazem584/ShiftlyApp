import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/employee_experience/presentation/employee_schedule_week_header.dart';
import 'package:shiftly/features/employee_experience/presentation/shift_progress_bar.dart';
import 'package:shiftly/features/fixed_shifts/presentation/widgets/shift_drop_days.dart';
import 'package:shiftly/features/reports/domain/attendance_report.dart';
import 'package:shiftly/features/reports/presentation/attendance_reports_cubit.dart';
import 'package:shiftly/features/reports/presentation/widgets/month_comparison.dart';

import 'support/report_fixtures.dart';

class _Reports implements AttendanceReportRepository {
  bool wrong = false;
  final ranges = <String>[];
  @override
  Future<AttendanceReport> load({
    required String workspaceId,
    required String workspaceName,
    required String timezone,
    required ReportRange range,
    required bool Function() isCurrent,
  }) async {
    ranges.add(range.startKey);
    return fixtureReport(
      range: range,
      workspaceId: wrong ? 'other' : workspaceId,
    );
  }
}

void main() {
  test('comparison rejects other workspaces and invalidated reports', () async {
    final repo = _Reports();
    final cubit = AttendanceReportsCubit(repo)..bindSession(reportScope);
    addTearDown(cubit.close);
    await cubit.load(range: reportRange);
    final base = cubit.state.report!;
    repo.wrong = true;
    await expectLater(cubit.previousMonth(base), throwsFormatException);
    expect(cubit.state.report, same(base));
    cubit.bindSession(null);
    expect(() => cubit.previousMonth(base), throwsStateError);
  });
  testWidgets('comparison loads on demand, retries and preserves the report', (
    tester,
  ) async {
    final repo = _Reports();
    final cubit = AttendanceReportsCubit(repo)..bindSession(reportScope);
    addTearDown(cubit.close);
    await cubit.load(range: reportRange);
    final base = cubit.state.report!;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: BlocProvider.value(
              value: cubit,
              child: MonthComparison(report: base, employee: 'employee'),
            ),
          ),
        ),
      ),
    );
    expect(repo.ranges, ['2026-10-01']);
    repo.wrong = true;
    await tester.tap(find.text('Compare with previous month'));
    await tester.pumpAndSettle();
    repo.wrong = false;
    await tester.tap(find.text('Unable to compare. Try again'));
    await tester.pumpAndSettle();
    expect(find.text('2026-09'), findsOneWidget);
    expect(repo.ranges.last, '2026-09-01');
    expect(cubit.state.report, same(base));
  });
  testWidgets(
    'drag selects the day without a submission and tap stays available',
    (tester) async {
      final picked = <int>[];
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ShiftDropDays(
              template: 'Night',
              days: const {},
              busy: false,
              onDayToggled: (day, _) => picked.add(day),
            ),
          ),
        ),
      );
      final start = tester.getCenter(find.byIcon(Icons.drag_indicator));
      final end = tester.getCenter(find.byKey(const Key('weekday-3')));
      final gesture = await tester.startGesture(start);
      await gesture.moveTo(end);
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('weekday-4')));
      expect(picked, [3, 4]);
    },
  );
  for (final width in [320.0, 768.0, 1440.0]) {
    testWidgets('week navigation and shift ring at $width', (tester) async {
      await tester.binding.setSurfaceSize(Size(width, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      var moved = 0;
      final start = DateTime.utc(2026, 1, 1);
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(width == 768 ? 'en' : 'ar'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: width == 768 ? ThemeData.light() : ThemeData.dark(),
          home: Scaffold(
            body: ListView(
              children: [
                EmployeeScheduleWeekHeader(
                  firstDay: 1,
                  lastDay: 7,
                  month: start,
                  timezone: 'UTC',
                  busy: false,
                  onMove: (v) => moved = v,
                ),
                ShiftProgressBar(
                  scheduledStartAt: start,
                  scheduledEndAt: start.add(const Duration(hours: 8)),
                  now: start.add(const Duration(hours: 4)),
                  isOpen: true,
                  onHero: true,
                  timezone: 'UTC',
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('50%'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.chevron_right));
      await tester.pumpAndSettle();
      expect(moved, 1);
      expect(tester.takeException(), isNull);
    });
  }
}

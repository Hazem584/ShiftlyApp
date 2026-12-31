import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/employee_experience/presentation/day_filter.dart';
import 'package:shiftly/features/employee_experience/presentation/employee_schedule_day_strip.dart';
import 'package:shiftly/features/employee_experience/presentation/shift_progress_bar.dart';
import 'package:shiftly/features/fixed_shifts/presentation/widgets/shift_drop_days.dart';
import 'package:shiftly/features/notifications/domain/entities/notification_models.dart';
import 'package:shiftly/features/notifications/presentation/inbox_sections.dart';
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
  test('inbox groups newest first by local day and topic', () {
    NotificationRecord row(String id, int hour, NotificationType type) =>
        NotificationRecord(
          id: id,
          type: type,
          title: id,
          message: id,
          createdAt: DateTime.utc(2026, 1, 1, hour),
          updatedAt: DateTime.utc(2026),
        );
    final groups = inboxSections([
      row('a', 20, NotificationType.shiftUpdated),
      row('b', 22, NotificationType.shiftAssigned),
      row('c', 23, NotificationType.shiftReminder),
      row('d', 23, NotificationType.taskReminder),
    ], 'Africa/Cairo');
    expect(groups.length, 3);
    expect(groups[('2026-01-02', 'Shifts')]!.map((e) => e.id), ['c', 'b']);
    expect(groups.keys.last.$1, '2026-01-01');
    expect(inboxSections([], 'UTC'), isEmpty);
  });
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
    testWidgets('day selection and shift ring at $width', (tester) async {
      await tester.binding.setSurfaceSize(Size(width, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));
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
                DayFilter(
                  builder: (day, select) => Column(
                    children: [
                      EmployeeScheduleDayStrip(
                        firstDay: 1,
                        lastDay: 7,
                        month: start,
                        timezone: 'UTC',
                        activeDays: const {2},
                        selected: day,
                        onSelect: select,
                      ),
                      Text('selected-$day'),
                    ],
                  ),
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
      await tester.tap(find.text('2'));
      await tester.pumpAndSettle();
      expect(find.text('selected-2'), findsOneWidget);
      await tester.tap(find.text('2'));
      await tester.pumpAndSettle();
      expect(find.text('selected-null'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}

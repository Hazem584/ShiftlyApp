import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/theme/app_theme.dart';
import 'package:shiftly/core/widgets/hub_section_navigation.dart';
import 'package:shiftly/features/manager_experience/presentation/manager_appearance.dart';
import 'package:shiftly/features/reports/domain/attendance_report.dart';
import 'package:shiftly/features/reports/presentation/attendance_reports_cubit.dart';
import 'package:shiftly/features/reports/presentation/attendance_reports_screen.dart';

import 'support/report_fixtures.dart';

class _Preview implements AttendanceReportRepository {
  int calls = 0;
  @override
  Future<AttendanceReport> load({
    required String workspaceId,
    required String workspaceName,
    required String timezone,
    required ReportRange range,
    required bool Function() isCurrent,
  }) async {
    calls++;
    return fixtureReport(
      range: range,
      employees: const [
        ReportEmployee('employee', 'أحمد', monthlySalary: 8000, hourlyRate: 50),
        ReportEmployee('second', 'منى', monthlySalary: 9500, hourlyRate: 55),
      ],
      records: [
        for (int i = 1; i <= 15; i++)
          reportRecord(
            id: 'r$i',
            clockIn: DateTime.utc(2026, 10, i, 7),
            late: i % 6 == 0 ? 15 : 0,
            dayStatus: i == 14 ? 'ABSENT' : null,
            overtime: 30,
          ),
      ],
    );
  }
}

void main() {
  test('same day multiple late shifts count once for the chart', () {
    final report = fixtureReport(
      records: [
        reportRecord(),
        reportRecord(id: 'second'),
      ],
    );
    expect(report.totalsFor(null).late, 2);
    expect(report.totalsFor(null).lateDays, 1);
    expect(report.rowsFor(null), same(report.rowsFor(null)));
  });
  test('duplicate report loads only request once', () async {
    final repo = _Preview();
    final cubit = AttendanceReportsCubit(repo)..bindSession(reportScope);
    addTearDown(cubit.close);
    await Future.wait([
      cubit.load(range: reportRange),
      cubit.load(range: reportRange),
    ]);
    expect(repo.calls, 1);
    expect(cubit.state.report, isNotNull);
  });
  for (final ar in [true, false]) {
    testWidgets('Reports and payroll layout ar=$ar', (tester) async {
      const capture = bool.fromEnvironment('REPORT_PREVIEW');
      if (capture) {
        for (final (name, path) in [
          ('Cairo', 'assets/fonts/Cairo-Variable.ttf'),
          ('InterTight', 'assets/fonts/InterTight-Variable.ttf'),
          ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
        ]) {
          await (FontLoader(name)..addFont(rootBundle.load(path))).load();
        }
      }
      tester.view.physicalSize = ar
          ? const Size(410, 1160)
          : const Size(960, 940);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final cubit = AttendanceReportsCubit(
        _Preview(),
        now: () => DateTime.utc(2026, 10, 10),
      )..bindSession(reportScope);
      addTearDown(cubit.close);
      final key = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: BlocProvider.value(
            value: cubit,
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: ar ? AppTheme.lightTheme() : AppTheme.darkTheme(),
              locale: Locale(ar ? 'ar' : 'en'),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: const [
                AppLocalizations.delegate,
                ...GlobalMaterialLocalizations.delegates,
              ],
              home: const HubSectionNavigation(
                fallback: '/work',
                child: ManagerAppearance(child: AttendanceReportsScreen()),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('report-export-excel')), findsOneWidget);
      if (capture) {
        await tester.runAsync(() async {
          final picture =
              await (key.currentContext!.findRenderObject()
                      as RenderRepaintBoundary)
                  .toImage();
          final bytes = await picture.toByteData(
            format: ui.ImageByteFormat.png,
          );
          Directory('.artifacts').createSync(recursive: true);
          File('.artifacts/reports-${ar ? 'ar' : 'en'}.png')
              .writeAsBytesSync(bytes!.buffer.asUint8List());
          picture.dispose();
        });
      }
    });
  }
}

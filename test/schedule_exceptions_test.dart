import 'package:dio/dio.dart';
import 'package:excel/excel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/core/error/api_exception.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/fixed_shifts/data/api_schedule_exception_repository.dart';
import 'package:shiftly/features/fixed_shifts/domain/entities/schedule_exception.dart';
import 'package:shiftly/features/fixed_shifts/presentation/widgets/day_exception_notices.dart';
import 'package:shiftly/features/reports/data/attendance_report_exporter.dart';
import 'package:shiftly/features/reports/domain/report_export.dart';

import 'support/report_fixtures.dart';

Map<String, Object?> recordJson({String workspaceId = 'workspace'}) => {
  'id': 'exception',
  'workspaceId': workspaceId,
  'employeeMembershipId': null,
  'operationalDate': '2026-10-20',
  'kind': 'HOLIDAY',
  'status': 'ACTIVE',
  'reason': 'Public holiday',
  'createdByMembershipId': 'manager',
  'createdAt': '2026-10-12T12:00:00Z',
  'creatorName': 'Sam',
};

Widget app(Widget child, {bool arabic = false}) => MaterialApp(
  locale: Locale(arabic ? 'ar' : 'en'),
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: const [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  home: Scaffold(body: child),
);

void main() {
  test('API sends holiday fields without an employee or template and rejects foreign workspace data', () async {
    final dio = Dio();
    RequestOptions? captured;
    var foreign = false;
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          captured = options;
          handler.resolve(
            Response<Object?>(
              requestOptions: options,
              statusCode: 200,
              data: recordJson(workspaceId: foreign ? 'other' : 'workspace'),
            ),
          );
        },
      ),
    );
    final repository = ApiScheduleExceptionRepository(dio);
    await repository.create(
      'workspace',
      clientExceptionId: 'client',
      kind: 'HOLIDAY',
      operationalDate: '2026-10-20',
      reason: 'Public holiday',
    );
    expect(captured!.path, '/workspaces/workspace/schedule-exceptions');
    expect(captured!.data, {
      'clientExceptionId': 'client',
      'kind': 'HOLIDAY',
      'operationalDate': '2026-10-20',
      'reason': 'Public holiday',
    });
    foreign = true;
    await expectLater(
      repository.create(
        'workspace',
        clientExceptionId: 'client',
        kind: 'HOLIDAY',
        operationalDate: '2026-10-20',
        reason: 'Public holiday',
      ),
      throwsA(isA<ApiException>()),
    );
    dio.close();
  });
  test('audit parses the saved schedule, creator and cancellation', () {
    final record = ScheduleException.fromJson({
      ...recordJson(),
      'kind': 'SHIFT',
      'scheduleSnapshot': {'name': 'Night'},
      'originalSchedule': {
        'schedule': {'name': 'Morning'},
      },
      'status': 'CANCELLED',
      'cancellationReason': 'Coverage ended',
      'cancelledAt': '2026-10-12T15:00Z',
      'cancellerName': 'Mona',
    });
    expect(record.shiftName, 'Night');
    expect(record.originalShiftName, 'Morning');
    expect(record.active, false);
    expect(record.creatorName, 'Sam');
    expect(record.cancellerName, 'Mona');
  });
  testWidgets(
    'Arabic rest-day notice explains the date and has no check-in action on a narrow screen',
    (tester) async {
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        app(
          const DayExceptionNotices(
            notices: [
              ScheduleExceptionNotice(
                operationalDate: '2026-10-20',
                kind: 'DAY_OFF',
                reason: 'راحة بدل الشيفت السابق',
              ),
            ],
          ),
          arabic: true,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('2026-10-20'), findsOneWidget);
      expect(
        find.text('مش مطلوب منك تسجّل حضور الشيفت الأساسي في اليوم ده.'),
        findsOneWidget,
      );
      expect(find.byType(FilledButton), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
  test('report exports use the saved occurrence interval', () async {
    final file = await AttendanceReportExporter().create(
      fixtureReport(records: [reportRecord()]),
      format: ReportFileFormat.excel,
      strings: ReportLabels(const AppLocalizations(Locale('en')).text),
    );
    final rows = Excel.decodeBytes(file.bytes).tables['Details']!.rows;
    expect((rows[0][8]!.value as TextCellValue).value.text, 'Saved schedule');
    expect(
      (rows[0][9]!.value as TextCellValue).value.text,
      'Schedule exception reason',
    );
    expect((rows[1][8]!.value as TextCellValue).value.text, contains('10:00'));
    expect(
      (rows[1][8]!.value as TextCellValue).value.text,
      contains('6:00 PM'),
    );
  });
}

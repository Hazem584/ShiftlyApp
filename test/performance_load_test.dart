import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/features/reports/data/report_ledger.dart';
import 'package:shiftly/features/reports/domain/attendance_report.dart';
import 'package:shiftly/features/tasks/domain/personal_task.dart';
import 'package:shiftly/features/tasks/presentation/widgets/task_countdown.dart';

void main() {
  test(
    'ledger loads only aggregates and rejects mismatched workspaces',
    () async {
      final dio = Dio();
      final range = ReportRange(DateTime.utc(2026), DateTime.utc(2026, 1, 31));
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            handler.resolve(
              Response(
                requestOptions: options,
                data: {
                  'workspaceId': 'ws',
                  ...options.queryParameters,
                  'policy': {'currency': 'EGP'},
                  'employees': {
                    'a': {'advances': 1, 'bonuses': 451.25, 'penalties': 3},
                  },
                },
              ),
            );
          },
        ),
      );
      final ledger = await fetchReportLedger(dio, 'ws', range);
      expect(ledger.totals['a']!.bonuses, 451.25);
      await expectLater(
        fetchReportLedger(dio, 'other', range),
        throwsFormatException,
      );
    },
  );

  testWidgets(
    'compact countdown wakes on the minute boundary, then stops when overdue',
    (tester) async {
      final start = tester.binding.clock.now();
      final task = PersonalTask(
        id: 'a',
        ownerId: 'a',
        workspaceId: 'w',
        title: 'Task',
        description: '',
        dueAt: start.add(const Duration(seconds: 90)),
        revision: 1,
        completed: false,
      );
      var reads = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TaskCountdown(
              task: task,
              compact: true,
              now: () {
                reads++;
                return tester.binding.clock.now();
              },
            ),
          ),
        ),
      );
      final initial = reads;
      await tester.pump(const Duration(seconds: 29));
      expect(reads, initial);
      await tester.pump(const Duration(seconds: 1));
      expect(reads, initial + 1);
      await tester.pump(const Duration(seconds: 60));
      expect(find.text('Overdue'), findsOneWidget);
      final stopped = reads;
      await tester.pump(const Duration(minutes: 2));
      expect(reads, stopped);
    },
  );
}

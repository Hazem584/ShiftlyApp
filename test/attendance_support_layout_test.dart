import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/features/attendance/presentation/widgets/attendance_records_list.dart';
import 'package:shiftly/features/support/domain/support_models.dart';
import 'package:shiftly/features/support/presentation/support_inbox_list.dart';

import 'support/report_fixtures.dart';

void main() {
  testWidgets('the recent attendance table fills its available width', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 1000,
              child: AttendanceRecordsList(
                records: [reportRecord()],
                timezone: 'Africa/Cairo',
              ),
            ),
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byType(DataTable)).width, 1000);
  });

  testWidgets('support reports have space between cards', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SupportInboxList(
            tickets: [
              for (final id in ['one', 'two'])
                SupportTicket(
                  id: id,
                  title: id,
                  description: '',
                  status: 'OPEN',
                  updatedAt: DateTime.utc(2026),
                ),
            ],
            loading: false,
            hasNext: false,
            error: null,
            onRefresh: () async {},
            onLoadMore: () {},
            onOpenTicket: (_) {},
          ),
        ),
      ),
    );
    final first = find.byKey(const ValueKey('support-ticket-one'));
    final second = find.byKey(const ValueKey('support-ticket-two'));
    expect(tester.getTopLeft(second).dy - tester.getBottomLeft(first).dy, 12);
  });
}

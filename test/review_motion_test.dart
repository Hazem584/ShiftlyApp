import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/core/widgets/review_queue.dart';
import 'package:shiftly/features/attendance/presentation/widgets/attendance_highlight.dart';
import 'package:shiftly/features/attendance/presentation/widgets/attendance_records_list.dart';

import 'support/report_fixtures.dart';

void main() {
  testWidgets('only removed requests collapse and cannot be activated again', (
    tester,
  ) async {
    var taps = 0;
    Widget queue(List<String> names) => MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: ReviewQueue(
            cards: [
              for (final name in names)
                TextButton(
                  key: ValueKey(name),
                  onPressed: () => taps++,
                  child: Text(name),
                ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpWidget(queue(['A', 'B', 'C']));
    await tester.pumpWidget(queue(['A', 'B', 'C']));
    expect(find.text('B'), findsOneWidget);
    await tester.pumpWidget(queue(['A', 'C']));
    await tester.pump(const Duration(milliseconds: 80));
    expect(find.text('B'), findsOneWidget);
    expect(find.text('B').hitTestable(), findsNothing);
    await tester.pumpWidget(queue(['A', 'D', 'C']));
    await tester.pumpAndSettle();
    expect(find.text('B'), findsNothing);
    expect(find.text('D'), findsOneWidget);
    await tester.tap(find.text('C'));
    expect(taps, 1);
  });

  for (final width in [360.0, 1024.0]) {
    testWidgets(
      'manager highlights new punches and changed clock-outs at $width',
      (tester) async {
        await tester.binding.setSurfaceSize(Size(width, 760));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        Widget records(bool changed) => MaterialApp(
          theme: width > 600 ? ThemeData.dark() : ThemeData.light(),
          home: Scaffold(
            body: Directionality(
              textDirection: TextDirection.rtl,
              child: SingleChildScrollView(
                child: AttendanceRecordsList(
                  timezone: 'Africa/Cairo',
                  highlightUpdates: true,
                  records: [
                    if (changed) reportRecord(id: 'new', open: true),
                    reportRecord(id: 'active', open: !changed),
                    reportRecord(id: 'unchanged'),
                  ],
                ),
              ),
            ),
          ),
        );
        Iterable<String> highlights() => tester
            .widgetList<AttendanceHighlight>(find.byType(AttendanceHighlight))
            .where((w) => w.changed)
            .map((w) => w.record.id);
        await tester.pumpWidget(records(false));
        expect(highlights(), isEmpty);
        await tester.pumpWidget(records(true));
        expect(highlights(), unorderedEquals(['new', 'active']));
        await tester.pumpAndSettle();
        await tester.pumpWidget(records(true));
        expect(highlights(), isEmpty);
        expect(tester.takeException(), isNull);
      },
    );
  }
}

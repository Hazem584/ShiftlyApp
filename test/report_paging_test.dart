import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/core/widgets/page_action_bar.dart';
import 'package:shiftly/features/reports/presentation/report_table.dart';

class _Rows extends DataTableSource {
  final seen = <int>{};
  @override
  DataRow getRow(int index) {
    seen.add(index);
    return DataRow.byIndex(
      index: index,
      cells: [DataCell(Text('Person $index')), const DataCell(Text('15'))],
    );
  }

  @override
  int get rowCount => 24;
  @override
  bool get isRowCountApproximate => false;
  @override
  int get selectedRowCount => 0;
}

void main() {
  testWidgets('Only ten records are built at a time on a phone', (
    tester,
  ) async {
    final source = _Rows();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: SizedBox(
              width: 320,
              child: ReportTable(
                title: 'Summary',
                columns: const ['Employee', 'Worked hours'],
                source: source,
              ),
            ),
          ),
        ),
      ),
    );
    expect(source.seen.length, 10);
    expect(find.text('Person 10'), findsNothing);
    final next = find.byTooltip('Next page');
    await tester.ensureVisible(next);
    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(find.text('Person 10'), findsOneWidget);
    expect(source.seen.length, 20);
    expect(tester.takeException(), isNull);
  });
  testWidgets('The shared footer remains tappable at large text sizes', (
    tester,
  ) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          bottomNavigationBar: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: Center(
              heightFactor: 1,
              child: SizedBox(
                width: 300,
                child: PageActionBar(
                  label: 'Report a problem',
                  icon: Icons.add,
                  onPressed: () => tapped = true,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Report a problem'));
    expect(tapped, isTrue);
    expect(tester.takeException(), isNull);
  });
}

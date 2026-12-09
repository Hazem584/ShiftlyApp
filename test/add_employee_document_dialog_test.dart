import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/features/employees/presentation/dialogs/add_employee_document_dialog.dart';

void main() {
  testWidgets('the document dialog returns trimmed values when saved', (
    tester,
  ) async {
    AddEmployeeDocumentResult? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async =>
                  result = await showAddEmployeeDocumentDialog(context),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), ' Contract ');
    await tester.enterText(fields.at(1), ' 123 ');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(result?.title, 'Contract');
    expect(result?.documentNumber, '123');
    expect(tester.takeException(), isNull);
  });
}

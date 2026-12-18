import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/features/employees/presentation/widgets/employee_document_preview_dialog.dart';

void main() {
  testWidgets('employee image is previewed inside the dialog', (tester) async {
    final bytes = base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+a7XZQAAAAAElFTkSuQmCC',
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showEmployeeDocumentPreviewDialog(
                context,
                bytes: Future.value(bytes),
              ),
              child: const Text('Preview'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Preview'));
    await tester.pumpAndSettle();
    expect(find.byType(EmployeeDocumentPreviewDialog), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
    expect(find.byIcon(Icons.open_in_new_rounded), findsNothing);
  });
}

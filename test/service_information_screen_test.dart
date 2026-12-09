import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/features/communication/presentation/service_information_screen.dart';

void main() {
  testWidgets(
    'support keeps privacy and terms without the app information tile',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: ServiceInformationScreen()),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('app-information')), findsNothing);
      expect(find.byKey(const Key('privacy-policy-tile')), findsOneWidget);
      expect(find.byKey(const Key('terms-of-service-tile')), findsOneWidget);
    },
  );
}

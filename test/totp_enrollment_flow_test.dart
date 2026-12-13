import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/core/security/totp_enrollment.dart';
import 'package:shiftly/core/security/totp_two_factor_service.dart';
import 'package:shiftly/features/communication/presentation/two_factor_setup_dialog.dart';

class _EnrollmentService extends TotpTwoFactorService {
  String? accepted;
  @override
  Future<void> verifyTotp({
    required String factorId,
    required String code,
  }) async {
    accepted = '$factorId:$code';
  }
}

void main() {
  final enrollment = buildTotpEnrollment(
    'factor',
    'JBSWY3DPEHPK3PXP',
    null,
    'employee+ops@example.com',
  );
  test('authenticator QR identifies Shiftly and the exact email', () {
    final uri = Uri.parse(enrollment.uri);
    expect(uri.pathSegments.single, 'Shiftly:employee+ops@example.com');
    expect(uri.queryParameters['issuer'], 'Shiftly');
  });

  testWidgets('setup QR survives a background and resume cycle', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final service = _EnrollmentService();
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showTwoFactorSetupDialog(
                context,
                service: service,
                factorId: enrollment.factorId,
                secret: enrollment.secret,
                uri: enrollment.uri,
              ),
              child: const Text('Set up'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Set up'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('totp-setup-qr')), findsOneWidget);
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('totp-setup-qr')), findsOneWidget);
    await tester.enterText(find.byType(TextField), '012345');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Verify & enable'));
    await tester.pumpAndSettle();
    expect(service.accepted, 'factor:012345');
    expect(tester.takeException(), isNull);
  });
}

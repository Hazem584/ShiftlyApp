import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/error/failure.dart';
import 'package:shiftly/core/services/toast_service.dart';
import 'package:shiftly/features/auth/domain/entities/authentication_exception.dart';
import 'package:shiftly/features/auth/domain/repositories/password_recovery_service.dart';
import 'package:shiftly/features/settings/presentation/change_password_dialog.dart';
import 'package:shiftly/features/settings/presentation/preferences_screen.dart';

class _FakePasswordService implements PasswordRecoveryService {
  String? currentPassword;
  String? newPassword;
  Object? error;

  @override
  Future<void> sendResetEmail({required String email}) async {}

  @override
  Future<void> completeRecovery({
    required Uri recoveryUri,
    required String newPassword,
  }) async {}

  @override
  Future<void> clearPendingRecoverySession() async {}

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (error != null) throw error!;
    this.currentPassword = currentPassword;
    this.newPassword = newPassword;
  }
}

void main() {
  tearDown(() {
    if (getIt.isRegistered<PasswordRecoveryService>()) {
      getIt.unregister<PasswordRecoveryService>();
    }
  });

  testWidgets(
    'PreferencesScreen shows ChangePasswordTile only when registered',
    (tester) async {
      await tester.pumpWidget(const MaterialApp(home: PreferencesScreen()));
      expect(find.byKey(const Key('change-password-tile')), findsNothing);

      getIt.registerSingleton<PasswordRecoveryService>(_FakePasswordService());
      await tester.pumpWidget(
        const MaterialApp(
          key: ValueKey('with-service'),
          home: PreferencesScreen(),
        ),
      );
      expect(find.byKey(const Key('change-password-tile')), findsOneWidget);
    },
  );

  testWidgets(
    'ChangePasswordDialog validates fields, shows error, and succeeds',
    (tester) async {
      final service = _FakePasswordService();
      bool? result;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () async {
                  result = await showChangePasswordDialog(
                    context,
                    service: service,
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('change-password-submit')));
      await tester.pump();
      expect(find.text('Current password is required.'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('change-current-password')),
        'oldpass1',
      );
      await tester.enterText(
        find.byKey(const Key('change-new-password')),
        'oldpass1',
      );
      await tester.enterText(
        find.byKey(const Key('change-confirm-password')),
        'oldpass1',
      );
      await tester.tap(find.byKey(const Key('change-password-submit')));
      await tester.pump();
      expect(
        find.text('New password must be different from your current password.'),
        findsOneWidget,
      );

      await tester.enterText(
        find.byKey(const Key('change-new-password')),
        'newpass123',
      );
      await tester.enterText(
        find.byKey(const Key('change-confirm-password')),
        'mismatch',
      );
      await tester.tap(find.byKey(const Key('change-password-submit')));
      await tester.pump();
      expect(find.text('Passwords do not match.'), findsOneWidget);

      service.error = const AuthenticationException(
        Failure(
          message: 'Current password is incorrect.',
          kind: FailureKind.authentication,
        ),
      );
      await tester.enterText(
        find.byKey(const Key('change-confirm-password')),
        'newpass123',
      );
      await tester.tap(find.byKey(const Key('change-password-submit')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('change-password-error')), findsOneWidget);
      expect(find.text('Current password is incorrect.'), findsOneWidget);

      service.error = null;
      await tester.tap(find.byKey(const Key('change-password-submit')));
      await tester.pumpAndSettle();
      expect(result, isTrue);
      expect(service.currentPassword, 'oldpass1');
      expect(service.newPassword, 'newpass123');
      await tester.pump(const Duration(seconds: 4));
      ToastService.dismissAll();
    },
  );
}

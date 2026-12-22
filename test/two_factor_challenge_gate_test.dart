import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/security/totp_code_input_formatter.dart';
import 'package:shiftly/core/security/totp_error_message.dart';
import 'package:shiftly/core/security/totp_two_factor_service.dart';
import 'package:shiftly/core/security/two_factor_challenge_gate.dart';
import 'package:shiftly/features/auth/domain/entities/auth_session.dart';
import 'package:shiftly/features/auth/domain/repositories/authentication_service.dart';
import 'package:shiftly/features/settings/presentation/two_factor_disable_dialog.dart';
import 'package:shiftly/features/settings/presentation/two_factor_setup_dialog.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _FakeAuth implements AuthenticationService {
  _FakeAuth();
  AuthSession? session = const AuthSession(accessToken: 'tok');
  final _events = StreamController<AuthenticationEvent>.broadcast();

  @override
  Stream<AuthenticationEvent> get authStateChanges => _events.stream;
  @override
  AuthSession? get currentSession => session;
  @override
  Future<AuthSession?> refreshSession() async => session;
  @override
  Future<void> signOut() async => session = null;
  @override
  Future<AuthenticationResult> signIn({
    required String email,
    required String password,
  }) async => AuthenticationResult(session: session);
  @override
  Future<AuthenticationResult> signUp({
    required String email,
    required String password,
  }) async => AuthenticationResult(session: session);
  @override
  Future<void> resendSignUpVerification({required String email}) async {}
  Future<void> dispose() => _events.close();
}

class _FakeTotpService extends TotpTwoFactorService {
  Object? verifyError;
  String? lastCode;
  bool verified = false;
  bool disabled = false;

  @override
  Future<bool> needsVerification() async => !verified;

  @override
  Future<List<TotpFactorInfo>> listVerifiedFactors() async => const [
    TotpFactorInfo(id: 'f1', label: 'Authenticator'),
  ];

  @override
  Future<void> verifyTotp({
    required String factorId,
    required String code,
  }) async {
    lastCode = code;
    if (verifyError != null) throw verifyError!;
    verified = true;
  }

  @override
  Future<void> disableTotp(String factorId) async => disabled = true;
}

void main() {
  test('TotpCodeInputFormatter normalizes Arabic digits, limits to 6, and clears composing', () {
    const formatter = TotpCodeInputFormatter();
    final arabic = formatter.formatEditUpdate(
      TextEditingValue.empty,
      const TextEditingValue(
        text: '٠١-٢٣٤٥٦٧',
        composing: TextRange(start: 0, end: 8),
      ),
    );
    expect(arabic.text, '012345');
    expect(arabic.composing, TextRange.empty);

    final cleared = formatter.formatEditUpdate(
      const TextEditingValue(
        text: '444444',
        selection: TextSelection.collapsed(offset: 6),
      ),
      TextEditingValue.empty,
    );
    expect(cleared.text, '');
    final next = formatter.formatEditUpdate(
      cleared,
      const TextEditingValue(text: '2', composing: TextRange(start: 0, end: 1)),
    );
    expect(next.text, '2');
    expect(next.composing, TextRange.empty);
  });

  testWidgets(
    'twoFactorErrorMessage maps AuthApiException in English and Arabic',
    (tester) async {
      late String invalidEn, invalidAr, rateLimit, retryable;
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: Builder(
            builder: (context) {
              invalidEn = twoFactorErrorMessage(
                context,
                const AuthApiException(
                  'Invalid TOTP code entered',
                  statusCode: '422',
                  code: 'mfa_verification_failed',
                ),
              );
              rateLimit = twoFactorErrorMessage(
                context,
                const AuthApiException('rate limit', statusCode: '429'),
              );
              retryable = twoFactorErrorMessage(
                context,
                AuthRetryableFetchException(),
              );
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('ar'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: Builder(
            builder: (context) {
              invalidAr = twoFactorErrorMessage(
                context,
                const AuthApiException(
                  'Invalid TOTP code entered',
                  statusCode: '422',
                  code: 'mfa_verification_failed',
                ),
              );
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(invalidEn, 'Invalid verification code. Please try again.');
      expect(invalidAr, 'رمز التحقق غير صحيح. حاول مرة أخرى.');
      expect(rateLimit, 'Too many attempts. Please wait and try again.');
      expect(retryable, 'Check your internet connection and try again.');
    },
  );

  testWidgets(
    'TwoFactorChallengeGate shows invalid OTP without Overlay crash and clears input',
    (tester) async {
      final auth = _FakeAuth();
      addTearDown(auth.dispose);
      final service = _FakeTotpService()
        ..verifyError = const AuthApiException(
          'Invalid TOTP code entered',
          statusCode: '422',
          code: 'mfa_verification_failed',
        );
      await tester.pumpWidget(
        MaterialApp(
          builder: (_, child) => TwoFactorChallengeGate(
            authentication: auth,
            service: service,
            child: child!,
          ),
          home: const Scaffold(body: Text('UNLOCKED')),
        ),
      );
      await tester.pumpAndSettle();

      final field = find.byKey(const Key('two-factor-code-field'));
      await tester.enterText(field, '444444');
      await tester.tap(find.byKey(const Key('two-factor-verify-button')));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(
        find.text('Invalid verification code. Please try again.'),
        findsOneWidget,
      );
      expect(tester.widget<TextField>(field).controller!.text, '');

      await tester.enterText(field, '2');
      await tester.pump();
      expect(tester.widget<TextField>(field).controller!.text, '2');

      service.verifyError = null;
      await tester.enterText(field, '123456');
      await tester.tap(find.byKey(const Key('two-factor-verify-button')));
      await tester.pumpAndSettle();

      expect(service.lastCode, '123456');
      expect(find.text('UNLOCKED'), findsOneWidget);
    },
  );

  testWidgets(
    'setup and disable dialogs show invalid OTP error and clear input',
    (tester) async {
      final service = _FakeTotpService()
        ..verifyError = const AuthApiException(
          'Invalid TOTP code entered',
          statusCode: '422',
          code: 'mfa_verification_failed',
        );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TwoFactorSetupDialog(
              service: service,
              factorId: 'f1',
              secret: 'JBSWY3DPEHPK3PXP',
              uri: '',
            ),
          ),
        ),
      );
      await tester.enterText(find.byType(TextField), '444444');
      await tester.pump();
      await tester.tap(find.text('Verify & enable'));
      await tester.pumpAndSettle();
      expect(
        find.text('Invalid verification code. Please try again.'),
        findsOneWidget,
      );
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        '',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TwoFactorDisableDialog(service: service, factorId: 'f1'),
          ),
        ),
      );
      await tester.enterText(find.byType(TextField), '444444');
      await tester.pump();
      await tester.tap(find.text('Disable'));
      await tester.pumpAndSettle();
      expect(
        find.text('Invalid verification code. Please try again.'),
        findsOneWidget,
      );
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        '',
      );
    },
  );
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shiftly/core/monitoring/diagnostic_redaction.dart';
import 'package:shiftly/core/routing/safe_route_id.dart';
import 'package:shiftly/core/security/biometric_lock_gate.dart';
import 'package:shiftly/core/security/biometric_lock_service.dart';
import 'package:shiftly/core/security/secure_supabase_local_storage.dart';
import 'package:shiftly/core/security/totp_two_factor_service.dart';
import 'package:shiftly/features/auth/domain/entities/auth_session.dart';
import 'package:shiftly/features/auth/domain/repositories/authentication_service.dart';
import 'package:shiftly/features/chat/data/stream/stream_attachment_url.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart' as stream;
import 'package:supabase_flutter/supabase_flutter.dart' as supa;

class _FakeSecureStorage extends Fake implements FlutterSecureStorage {
  final Map<String, String> values = {};

  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => values[key];

  @override
  Future<void> write({
    required String key,
    required String? value,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    if (value == null) {
      values.remove(key);
    } else {
      values[key] = value;
    }
  }

  @override
  Future<void> delete({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    values.remove(key);
  }
}

class _FakeMfa extends Fake implements supa.GoTrueMFAApi {
  _FakeMfa({this.throwOnAal = false, this.aal});
  final bool throwOnAal;
  final supa.AuthMFAGetAuthenticatorAssuranceLevelResponse? aal;

  @override
  supa.AuthMFAGetAuthenticatorAssuranceLevelResponse
  getAuthenticatorAssuranceLevel([String? jwt]) {
    if (throwOnAal) throw Exception('aal failure');
    return aal!;
  }
}

class _FakeGoTrue extends Fake implements supa.GoTrueClient {
  _FakeGoTrue({required this.session, required this.mfaApi});
  final supa.Session? session;
  final _FakeMfa mfaApi;

  @override
  supa.Session? get currentSession => session;

  @override
  supa.GoTrueMFAApi get mfa => mfaApi;
}

class _FakeBiometricService extends Fake implements BiometricLockService {
  _FakeBiometricService({required this.enabled, required this.supported});
  final bool enabled;
  final bool supported;

  @override
  bool isEnabled() => enabled;

  @override
  Future<bool> isSupported() async => supported;

  @override
  Future<bool> authenticate(String reason) async => false;
}

class _FakeAuth extends Fake implements AuthenticationService {
  _FakeAuth(this.signOutCompleter);
  final Completer<void> signOutCompleter;
  var signOutCalls = 0;

  @override
  AuthSession? get currentSession => const AuthSession(accessToken: 'tok');

  @override
  Future<void> signOut() async {
    signOutCalls += 1;
    await signOutCompleter.future;
  }
}

void main() {
  test(
    'SecureSupabaseLocalStorage migrates legacy key and cleans up',
    () async {
      const key = 'sb-demo-auth-token';
      SharedPreferences.setMockInitialValues({key: 'legacy-session'});
      final prefs = await SharedPreferences.getInstance();
      final secure = _FakeSecureStorage();
      final storage = SecureSupabaseLocalStorage(
        persistSessionKey: key,
        secureStorage: secure,
        legacyPreferences: prefs,
      );

      await storage.initialize();
      expect(secure.values[key], 'legacy-session');
      expect(prefs.getString(key), isNull);
      expect(await storage.hasAccessToken(), isTrue);

      await storage.persistSession('next-session');
      expect(await storage.accessToken(), 'next-session');

      await storage.removePersistedSession();
      expect(secure.values[key], isNull);
      expect(await storage.hasAccessToken(), isFalse);
    },
  );

  test('TotpTwoFactorService.needsVerification fails closed', () async {
    final supa.Session session = supa.Session(
      accessToken: 'tok',
      tokenType: 'bearer',
      user: const supa.User(
        id: 'u1',
        appMetadata: {},
        userMetadata: {},
        aud: 'authenticated',
        createdAt: '2026-01-01T00:00:00Z',
      ),
    );
    final throwing = TotpTwoFactorService(
      clientProvider: () =>
          _FakeGoTrue(session: session, mfaApi: _FakeMfa(throwOnAal: true)),
    );
    expect(await throwing.needsVerification(), isTrue);

    final aal1To2 = TotpTwoFactorService(
      clientProvider: () => _FakeGoTrue(
        session: session,
        mfaApi: _FakeMfa(
          aal: supa.AuthMFAGetAuthenticatorAssuranceLevelResponse(
            currentLevel: supa.AuthenticatorAssuranceLevels.aal1,
            nextLevel: supa.AuthenticatorAssuranceLevels.aal2,
            currentAuthenticationMethods: const [],
          ),
        ),
      ),
    );
    expect(await aal1To2.needsVerification(), isTrue);

    final signedOut = TotpTwoFactorService(
      clientProvider: () =>
          _FakeGoTrue(session: null, mfaApi: _FakeMfa(throwOnAal: true)),
    );
    expect(await signedOut.needsVerification(), isFalse);
  });

  testWidgets('BiometricLockGate fails closed and awaits sign-out', (
    tester,
  ) async {
    final completer = Completer<void>();
    final auth = _FakeAuth(completer);
    await tester.pumpWidget(
      MaterialApp(
        home: BiometricLockGate(
          service: _FakeBiometricService(enabled: true, supported: false),
          authentication: auth,
          child: const Text('PROTECTED'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('PROTECTED'), findsNothing);
    expect(find.text('Sign out'), findsOneWidget);

    await tester.tap(find.text('Sign out'));
    await tester.pump();
    expect(auth.signOutCalls, 1);
    expect(find.text('PROTECTED'), findsNothing);

    completer.complete();
    await tester.pumpAndSettle();
    expect(find.text('PROTECTED'), findsOneWidget);
  });

  test('safe_route_id validates UUIDs and encodes safe segments', () {
    const valid = 'c551356a-e456-4a3e-a49a-9dd0caa7e790';
    expect(isValidRouteUuid(valid), isTrue);
    expect(requireSafeRouteId(valid), valid);
    expect(() => requireSafeRouteId('../admin'), throwsFormatException);
    expect(() => requireSafeRouteId('abc\n123'), throwsFormatException);
    expect(encodeRouteSegment('item 1'), 'item%201');
    expect(() => encodeRouteSegment('..'), throwsFormatException);
    expect(() => encodeRouteSegment('a/b'), throwsFormatException);
  });

  test('streamAttachmentUrl enforces trusted HTTPS hosts', () {
    stream.GetMessageResponse make(String url) =>
        stream.GetMessageResponse()
          ..message = stream.Message(
            id: 'm1',
            extraData: const {'cid': 'shiftly:g1'},
            attachments: [stream.Attachment(type: 'image', imageUrl: url)],
          );
    expect(
      streamAttachmentUrl(
        make('https://us-east.stream-io-cdn.com/photo.jpg'),
        'g1',
      ).url.host,
      'us-east.stream-io-cdn.com',
    );
    expect(
      streamAttachmentUrl(
        make('https://demo.supabase.co/storage/v1/object/sign/a.jpg'),
        'g1',
      ).url.host,
      'demo.supabase.co',
    );
    expect(
      () => streamAttachmentUrl(make('https://evil.example/a.jpg'), 'g1'),
      throwsFormatException,
    );
    expect(
      () => streamAttachmentUrl(
        make('http://us-east.stream-io-cdn.com/photo.jpg'),
        'g1',
      ),
      throwsFormatException,
    );
  });

  test('redactDiagnostic masks wss/otpauth URIs and sensitive keys', () {
    expect(
      redactDiagnostic('socket wss://secret.example/ws?t=1 failed', 200),
      contains('[url]'),
    );
    expect(
      redactDiagnostic('uri otpauth://totp/Shiftly?secret=ABCDEF', 200),
      contains('[url]'),
    );
    for (final key in ['jwt', 'otp', 'totp', 'phone', 'sessionid']) {
      expect(
        redactDiagnostic('{"$key":"sensitive-val"}', 200),
        contains('[redacted]'),
        reason: 'Expected $key to be redacted',
      );
    }
  });
}

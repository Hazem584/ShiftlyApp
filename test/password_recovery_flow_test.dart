import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shiftly/core/config/app_config.dart';
import 'package:shiftly/core/error/failure.dart';
import 'package:shiftly/core/routing/app_router.dart';
import 'package:shiftly/core/routing/session_route_intent.dart';
import 'package:shiftly/core/services/toast_service.dart';
import 'package:shiftly/core/session/session_coordinator.dart';
import 'package:shiftly/core/session/session_state.dart';
import 'package:shiftly/core/storage/active_workspace_storage.dart';
import 'package:shiftly/features/auth/data/supabase_password_recovery_service.dart';
import 'package:shiftly/features/auth/domain/entities/authentication_exception.dart';
import 'package:shiftly/features/auth/domain/entities/current_user.dart';
import 'package:shiftly/features/auth/domain/repositories/password_recovery_service.dart';
import 'package:shiftly/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:shiftly/features/auth/presentation/screens/reset_password_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'support/routing_auth.dart';
import 'support/routing_repository.dart';

final _testConfig = AppConfig.fromValues(
  supabaseUrl: 'https://example.supabase.co',
  supabasePublishableKey: 'anon-key',
  apiBaseUrl: 'https://api.example.com/api/v1',
);

final _fakeUser = User(
  id: 'u1',
  appMetadata: const {},
  userMetadata: const {},
  aud: 'authenticated',
  createdAt: '2026-01-01T00:00:00Z',
  email: 'user@shiftly.app',
);

class _FakeRecoveryClient extends GoTrueClient {
  _FakeRecoveryClient() : super(autoRefreshToken: false);

  String? resetEmail;
  String? resetRedirect;
  int exchangeCalls = 0;
  int updateCalls = 0;
  String? updatedPassword;
  bool failSamePasswordOnce = false;
  Session? session;

  @override
  Session? get currentSession => session;

  @override
  User? get currentUser => session?.user ?? _fakeUser;

  @override
  Future<void> resetPasswordForEmail(
    String email, {
    String? redirectTo,
    String? captchaToken,
  }) async {
    resetEmail = email;
    resetRedirect = redirectTo;
  }

  @override
  Future<AuthSessionUrlResponse> getSessionFromUrl(
    Uri originUrl, {
    bool storeSession = true,
  }) async {
    exchangeCalls += 1;
    session = Session(accessToken: 'rec', tokenType: 'bearer', user: _fakeUser);
    return AuthSessionUrlResponse(session: session!, redirectType: 'recovery');
  }

  @override
  Future<UserResponse> updateUser(
    UserAttributes attributes, {
    String? emailRedirectTo,
  }) async {
    updateCalls += 1;
    if (failSamePasswordOnce) {
      failSamePasswordOnce = false;
      throw const AuthApiException(
        'New password should be different from the old password.',
        code: 'same_password',
        statusCode: '422',
      );
    }
    updatedPassword = attributes.password;
    return UserResponse.fromJson({'user': _fakeUser.toJson()});
  }

  @override
  Future<AuthResponse> signInWithPassword({
    String? email,
    String? phone,
    required String password,
    String? captchaToken,
  }) async =>
      throw StateError('Must not call signInWithPassword on active client');
}

class _FakeRecoveryService implements PasswordRecoveryService {
  String? sentEmail;
  Uri? completedUri;
  String? completedPassword;
  int cleared = 0;
  Object? nextError;

  @override
  Future<void> sendResetEmail({required String email}) async {
    if (nextError != null) throw nextError!;
    sentEmail = email;
  }

  @override
  Future<void> completeRecovery({
    required Uri recoveryUri,
    required String newPassword,
  }) async {
    if (nextError != null) throw nextError!;
    completedUri = recoveryUri;
    completedPassword = newPassword;
  }

  @override
  Future<void> clearPendingRecoverySession() async => cleared += 1;

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {}
}

void main() {
  test('sendResetEmail normalizes email and passes redirectTo', () async {
    final client = _FakeRecoveryClient();
    addTearDown(client.dispose);
    final service = SupabasePasswordRecoveryService(client, _testConfig);
    await service.sendResetEmail(email: '  User@Shiftly.App ');
    expect(client.resetEmail, 'user@shiftly.app');
    expect(client.resetRedirect, 'shiftly://reset-password');
  });

  test('completeRecovery validates link, reuses exchanged session on retry, and clears session', () async {
    final client = _FakeRecoveryClient()..failSamePasswordOnce = true;
    addTearDown(client.dispose);
    var cleared = 0;
    final service = SupabasePasswordRecoveryService(
      client,
      _testConfig,
      clearSession: () async => cleared += 1,
    );
    await expectLater(
      service.completeRecovery(
        recoveryUri: Uri.parse(
          'https://shiftlyapp-ecru.vercel.app/reset-password',
        ),
        newPassword: 'password123',
      ),
      throwsA(isA<AuthenticationException>()),
    );
    final uri = Uri.parse('shiftly://reset-password?code=pkce123');
    await expectLater(
      service.completeRecovery(recoveryUri: uri, newPassword: 'password123'),
      throwsA(
        isA<AuthenticationException>().having(
          (e) => e.failure.message,
          'message',
          'New password must be different from your current password.',
        ),
      ),
    );
    expect(client.exchangeCalls, 1);
    expect(cleared, 0);
    await service.completeRecovery(
      recoveryUri: uri,
      newPassword: 'newpassword9',
    );
    expect(client.exchangeCalls, 1);
    expect(client.updatedPassword, 'newpassword9');
    expect(cleared, 1);
  });

  test(
    'changePassword verifies current password without downgrading session',
    () async {
      final client = _FakeRecoveryClient();
      addTearDown(client.dispose);
      var verified = false;
      final service = SupabasePasswordRecoveryService(
        client,
        _testConfig,
        verifyCurrentPassword: ({required email, required password}) async {
          verified = email == 'user@shiftly.app' && password == 'oldpass1';
          if (!verified) {
            throw const AuthenticationException(
              Failure(
                message: 'Current password is incorrect.',
                kind: FailureKind.authentication,
              ),
            );
          }
        },
      );
      await expectLater(
        service.changePassword(
          currentPassword: 'bad',
          newPassword: 'newpassword1',
        ),
        throwsA(isA<AuthenticationException>()),
      );
      await service
          .changePassword(currentPassword: 'oldpass1', newPassword: 'oldpass1')
          .catchError((_) {});
      await service.changePassword(
        currentPassword: 'oldpass1',
        newPassword: 'newpassword1',
      );
      expect(verified, isTrue);
      expect(client.updatedPassword, 'newpassword1');
    },
  );

  test(
    'SessionRouteIntent preserves reset-password deep links across startup',
    () {
      final intent = SessionRouteIntent();
      intent.remember(
        Uri.parse('shiftly://reset-password?code=abc#extra=1'),
        SessionStatus.initializing,
      );
      expect(intent.takeFor(SessionStatus.initializing), isNull);
      expect(
        intent.takeFor(SessionStatus.unauthenticated),
        '/reset-password?code=abc#extra=1',
      );
      expect(intent.takeFor(SessionStatus.unauthenticated), isNull);
    },
  );

  testWidgets(
    'forgot and reset password routes are accessible while signed out',
    (tester) async {
      final auth = RoutingAuth()..session = null;
      addTearDown(auth.events.close);
      final coordinator = SessionCoordinator(
        auth,
        RoutingRepository(
          CurrentUser(
            id: 'u1',
            createdAt: DateTime.utc(2026),
            updatedAt: DateTime.utc(2026),
            memberships: const [],
          ),
        ),
        MemoryActiveWorkspaceStorage(),
      );
      final router = createAppRouter(sessionCoordinator: coordinator);
      addTearDown(router.dispose);
      await coordinator.initialize();
      router.go('/forgot-password');
      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('forgot-email')), findsOneWidget);
      router.go('/reset-password?code=abc');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('reset-password')), findsOneWidget);
    },
  );

  testWidgets(
    'ForgotPasswordScreen validates, sends, and shows confirmation card',
    (tester) async {
      final service = _FakeRecoveryService();
      final router = GoRouter(
        initialLocation: '/forgot-password',
        routes: [
          GoRoute(
            path: '/forgot-password',
            builder: (_, _) => ForgotPasswordScreen(service: service),
          ),
          GoRoute(path: '/login', builder: (_, _) => const Text('LOGIN')),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.tap(find.byKey(const Key('forgot-submit')));
      await tester.pump();
      expect(find.text('Enter a valid email address'), findsOneWidget);
      await tester.enterText(find.byKey(const Key('forgot-email')), 'a@b.com');
      await tester.tap(find.byKey(const Key('forgot-submit')));
      await tester.pumpAndSettle();
      expect(service.sentEmail, 'a@b.com');
      expect(find.byKey(const Key('forgot-sent-card')), findsOneWidget);
      await tester.pump(const Duration(seconds: 4));
      ToastService.dismissAll();
    },
  );

  testWidgets(
    'ResetPasswordScreen validates match, submits URI, and shows errors',
    (tester) async {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final service = _FakeRecoveryService();
      final uri = Uri.parse(
        'https://shiftlyapp-ecru.vercel.app/reset-password?code=xyz',
      );
      final router = GoRouter(
        initialLocation: '/reset-password',
        routes: [
          GoRoute(
            path: '/reset-password',
            builder: (_, _) =>
                ResetPasswordScreen(recoveryUri: uri, service: service),
          ),
          GoRoute(path: '/login', builder: (_, _) => const Text('LOGIN')),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.enterText(
        find.byKey(const Key('reset-password')),
        '12345678',
      );
      await tester.enterText(
        find.byKey(const Key('reset-confirm-password')),
        '87654321',
      );
      await tester.ensureVisible(find.byKey(const Key('reset-submit')));
      await tester.tap(find.byKey(const Key('reset-submit')));
      await tester.pump();
      expect(find.text('Passwords do not match.'), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('reset-confirm-password')),
        '12345678',
      );
      service.nextError = const AuthenticationException(
        Failure(
          message:
              'This reset link is invalid or has expired. Request a new one.',
          kind: FailureKind.authentication,
        ),
      );
      await tester.ensureVisible(find.byKey(const Key('reset-submit')));
      await tester.tap(find.byKey(const Key('reset-submit')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('reset-error')), findsOneWidget);
      service.nextError = null;
      await tester.ensureVisible(find.byKey(const Key('reset-submit')));
      await tester.tap(find.byKey(const Key('reset-submit')));
      await tester.pumpAndSettle();
      expect(service.completedUri, uri);
      expect(service.completedPassword, '12345678');
      expect(find.text('LOGIN'), findsOneWidget);
      await tester.pump(const Duration(seconds: 4));
      ToastService.dismissAll();
    },
  );
}

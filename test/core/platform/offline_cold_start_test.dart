import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/platform/platform_gate.dart';
import 'package:shiftly/core/session/offline_session_cache.dart';
import 'package:shiftly/features/auth/domain/entities/auth_session.dart';
import 'package:shiftly/features/auth/domain/entities/current_user.dart';

import '../../support/onboarding_test_auth.dart';

class _OfflineAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    throw DioException(
      requestOptions: options,
      type: DioExceptionType.connectionError,
      error: 'No internet',
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  testWidgets(
    'PlatformGate allows signed-in users through when offline',
    (tester) async {
      final auth = OnboardingTestAuth()
        ..session = const AuthSession(accessToken: 'cached-token');
      final public = Dio()..httpClientAdapter = _OfflineAdapter();
      final api = Dio()..httpClientAdapter = _OfflineAdapter();
      await tester.pumpWidget(
        MaterialApp(
          home: PlatformGate(
            statusClient: public,
            apiClient: api,
            authentication: auth,
            child: const Scaffold(body: Text('Employee Dashboard')),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Employee Dashboard'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await auth.events.close();
    },
  );

  test('OfflineSessionCache saves, reads, and clears CurrentUser', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await getIt.reset();
    getIt.registerSingleton<SharedPreferences>(prefs);

    final user = CurrentUser(
      id: 'u-1',
      email: 'emp@example.com',
      fullName: 'Adel',
      createdAt: DateTime.utc(2026, 12, 1),
      updatedAt: DateTime.utc(2026, 12, 6),
      memberships: [
        WorkspaceMembership(
          id: 'm-1',
          role: WorkspaceRole.employee,
          status: MembershipStatus.active,
          workspace: const Workspace(
            id: 'ws-1',
            name: 'Instock',
            code: 'INS',
            timezone: 'Africa/Cairo',
          ),
        ),
      ],
    );

    await saveOfflineSessionUser(user);
    final restored = await readOfflineSessionUser();
    expect(restored?.id, 'u-1');
    expect(restored?.memberships.single.workspace.name, 'Instock');

    await clearOfflineSessionUser();
    expect(await readOfflineSessionUser(), isNull);
    await getIt.reset();
  });
}

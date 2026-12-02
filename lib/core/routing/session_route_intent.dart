import 'dart:async';

import 'package:shiftly/core/routing/pending_join_code_store.dart';
import 'package:shiftly/core/session/session_state.dart';

/// Holds a browser entry URL while authentication restores the session.
class SessionRouteIntent {
  Uri? _destination;
  static const _public = {
    '/',
    '/session',
    '/onboarding',
    '/login',
    '/register',
    '/verify-email',
    '/profile-setup',
    '/offline',
    '/session-error',
  };

  void remember(Uri uri, SessionStatus status) {
    final normalizedJoin = _normalizeJoinUri(uri);
    if (normalizedJoin != null) {
      final invite = normalizedJoin.queryParameters['invite'];
      if (invite != null && invite.isNotEmpty) {
        unawaited(PendingJoinCodeStore.save(invite));
      }
      if (status == SessionStatus.initializing ||
          status == SessionStatus.loadingCurrentUser ||
          status == SessionStatus.unauthenticated ||
          status == SessionStatus.sessionExpired ||
          status == SessionStatus.authenticating ||
          status == SessionStatus.registering ||
          status == SessionStatus.emailVerificationRequired ||
          status == SessionStatus.profileSetupRequired) {
        _destination = normalizedJoin;
      }
      return;
    }
    if (status != SessionStatus.initializing &&
        status != SessionStatus.loadingCurrentUser) {
      return;
    }
    if (!_public.contains(uri.path) &&
        !uri.hasAuthority &&
        uri.scheme.isEmpty) {
      _destination ??= uri;
    }
  }

  Uri? _normalizeJoinUri(Uri uri) {
    final isJoinPath = uri.path == '/join';
    final isCustomSchemeJoin = uri.scheme == 'shiftly' && uri.host == 'join';
    if (!isJoinPath && !isCustomSchemeJoin) return null;
    final rawInvite =
        uri.queryParameters['invite'] ?? uri.queryParameters['code'];
    final trimmed = rawInvite?.trim().toUpperCase();
    return Uri(
      path: '/join',
      queryParameters: trimmed != null && trimmed.isNotEmpty
          ? <String, String>{'invite': trimmed}
          : null,
    );
  }

  String? takeFor(SessionStatus status) {
    if (status == SessionStatus.workspaceSelectionRequired) {
      if (_destination?.path != '/join') return null;
      final destination = _destination;
      _destination = null;
      return destination?.toString();
    }
    if (status != SessionStatus.authenticatedManager &&
        status != SessionStatus.authenticatedEmployee) {
      return null;
    }
    final destination = _destination;
    _destination = null;
    if (destination == null) return null;
    final employeeRoute =
        destination.path == '/employee' ||
        destination.path.startsWith('/employee/chat/');
    final sharedRoute =
        destination.path == '/support' ||
        destination.path.startsWith('/support/') ||
        destination.path == '/tasks' ||
        destination.path == '/assigned-tasks' ||
        destination.path == '/workspaces' ||
        destination.path == '/join' ||
        destination.path == '/team-work';
    if (status == SessionStatus.authenticatedEmployee &&
        !employeeRoute &&
        !sharedRoute) {
      return null;
    }
    if (status == SessionStatus.authenticatedManager && employeeRoute) {
      return null;
    }
    return destination.toString();
  }
}

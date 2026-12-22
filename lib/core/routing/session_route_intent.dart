import 'dart:async';

import 'package:shiftly/core/routing/pending_join_code_store.dart';
import 'package:shiftly/core/routing/session_route_rules.dart';
import 'package:shiftly/core/session/session_state.dart';

/// Holds a browser entry URL or custom-scheme deep link across redirects.
class SessionRouteIntent {
  Uri? _destination;
  static const _public = {
    '/',
    '/session',
    '/onboarding',
    '/login',
    '/register',
    '/forgot-password',
    '/verify-email',
    '/profile-setup',
    '/offline',
    '/session-error',
  };
  static const _preWorkspace = {
    SessionStatus.initializing,
    SessionStatus.loadingCurrentUser,
    SessionStatus.unauthenticated,
    SessionStatus.sessionExpired,
    SessionStatus.authenticating,
    SessionStatus.registering,
    SessionStatus.emailVerificationRequired,
    SessionStatus.profileSetupRequired,
  };

  static bool isCustomSchemeJoin(Uri uri) => isCustomSchemeJoinUri(uri);
  static bool isCustomSchemeReset(Uri uri) => isCustomSchemeResetUri(uri);

  void remember(Uri uri, SessionStatus status) {
    final normalizedReset = normalizeResetRouteUri(uri);
    if (normalizedReset != null) {
      if (status == SessionStatus.initializing ||
          status == SessionStatus.loadingCurrentUser ||
          isCustomSchemeResetUri(uri)) {
        _destination = normalizedReset;
      }
      return;
    }
    final normalizedJoin = normalizeJoinRouteUri(uri);
    if (normalizedJoin != null) {
      final invite = normalizedJoin.queryParameters['invite'];
      if (invite != null && invite.isNotEmpty) {
        unawaited(PendingJoinCodeStore.save(invite));
      }
      if (_preWorkspace.contains(status) || isCustomSchemeJoinUri(uri)) {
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

  String? takeFor(SessionStatus status) {
    if (_destination?.path == '/reset-password') {
      if (status == SessionStatus.initializing ||
          status == SessionStatus.loadingCurrentUser) {
        return null;
      }
      final destination = _destination;
      _destination = null;
      return destination?.toString();
    }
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
    return isAllowedIntentDestination(status, destination)
        ? destination.toString()
        : null;
  }
}

import 'dart:async';

import 'package:shiftly/core/routing/pending_join_code_store.dart';
import 'package:shiftly/core/routing/session_route_rules.dart';
import 'package:shiftly/core/session/session_state.dart';

/// Holds a browser entry URL or custom-scheme join link across redirects.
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

  static bool isCustomSchemeJoin(Uri uri) =>
      uri.scheme == 'shiftly' && uri.host == 'join';

  void remember(Uri uri, SessionStatus status) {
    final normalizedJoin = _normalizeJoinUri(uri);
    if (normalizedJoin != null) {
      final invite = normalizedJoin.queryParameters['invite'];
      if (invite != null && invite.isNotEmpty) {
        unawaited(PendingJoinCodeStore.save(invite));
      }
      if (_preWorkspace.contains(status) || isCustomSchemeJoin(uri)) {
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
    if (uri.path != '/join' && !isCustomSchemeJoin(uri)) return null;
    final raw = uri.queryParameters['invite'] ?? uri.queryParameters['code'];
    final trimmed = raw?.trim().toUpperCase();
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
    return isAllowedIntentDestination(status, destination)
        ? destination.toString()
        : null;
  }
}

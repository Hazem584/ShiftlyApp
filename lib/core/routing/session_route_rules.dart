import 'package:shiftly/core/session/session_state.dart';

bool isAllowedIntentDestination(SessionStatus status, Uri destination) {
  final path = destination.path;
  final employeeRoute =
      path == '/employee' || path.startsWith('/employee/chat/');
  final sharedRoute =
      path == '/support' ||
      path.startsWith('/support/') ||
      const {
        '/tasks',
        '/assigned-tasks',
        '/workspaces',
        '/join',
        '/team-work',
        '/reset-password',
      }.contains(path);
  if (status == SessionStatus.authenticatedEmployee &&
      !employeeRoute &&
      !sharedRoute) {
    return false;
  }
  if (status == SessionStatus.authenticatedManager && employeeRoute) {
    return false;
  }
  return true;
}

bool isCustomSchemeJoinUri(Uri uri) =>
    uri.scheme == 'shiftly' && uri.host == 'join';

bool isCustomSchemeResetUri(Uri uri) =>
    uri.scheme == 'shiftly' && uri.host == 'reset-password';

Uri? normalizeJoinRouteUri(Uri uri) {
  if (uri.path != '/join' && !isCustomSchemeJoinUri(uri)) return null;
  final raw = uri.queryParameters['invite'] ?? uri.queryParameters['code'];
  final trimmed = raw?.trim().toUpperCase();
  return Uri(
    path: '/join',
    queryParameters: trimmed != null && trimmed.isNotEmpty
        ? <String, String>{'invite': trimmed}
        : null,
  );
}

Uri? normalizeResetRouteUri(Uri uri) {
  if (uri.path != '/reset-password' && !isCustomSchemeResetUri(uri)) {
    return null;
  }
  return Uri(
    path: '/reset-password',
    query: uri.hasQuery ? uri.query : null,
    fragment: uri.fragment.isNotEmpty ? uri.fragment : null,
  );
}

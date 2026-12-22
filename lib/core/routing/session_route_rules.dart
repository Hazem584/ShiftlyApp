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

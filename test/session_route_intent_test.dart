import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/core/routing/session_route_intent.dart';
import 'package:shiftly/core/session/session_state.dart';

void main() {
  test('remembers /join?code=ABC123 while unauthenticated and consumes at workspace selection', () {
    final intent = SessionRouteIntent();

    intent.remember(
      Uri.parse('https://shiftly-app-smoky.vercel.app/join?code=ABC123'),
      SessionStatus.unauthenticated,
    );

    expect(intent.takeFor(SessionStatus.profileSetupRequired), isNull);
    expect(
      intent.takeFor(SessionStatus.workspaceSelectionRequired),
      '/join?code=ABC123',
    );
    expect(intent.takeFor(SessionStatus.workspaceSelectionRequired), isNull);
  });

  test('normalizes shiftly://join?code=XYZ789 for authenticated employee and manager', () {
    final intent = SessionRouteIntent();

    intent.remember(
      Uri.parse('shiftly://join?code=XYZ789'),
      SessionStatus.initializing,
    );

    expect(
      intent.takeFor(SessionStatus.authenticatedEmployee),
      '/join?code=XYZ789',
    );

    intent.remember(
      Uri.parse('shiftly://join?code=MGR111'),
      SessionStatus.loadingCurrentUser,
    );

    expect(
      intent.takeFor(SessionStatus.authenticatedManager),
      '/join?code=MGR111',
    );
  });
}

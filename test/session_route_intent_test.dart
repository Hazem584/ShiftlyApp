import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/core/routing/pending_join_code_store.dart';
import 'package:shiftly/core/routing/session_route_intent.dart';
import 'package:shiftly/core/session/session_state.dart';

void main() {
  tearDown(PendingJoinCodeStore.clear);

  test(
    'remembers /join?invite=ABC123 while unauthenticated and consumes at workspace selection',
    () async {
      final intent = SessionRouteIntent();

      intent.remember(
        Uri.parse('https://shiftlyapp-ecru.vercel.app/join?invite=ABC123'),
        SessionStatus.unauthenticated,
      );

      expect(await PendingJoinCodeStore.load(), 'ABC123');
      expect(intent.takeFor(SessionStatus.profileSetupRequired), isNull);
      expect(
        intent.takeFor(SessionStatus.workspaceSelectionRequired),
        '/join?invite=ABC123',
      );
      expect(intent.takeFor(SessionStatus.workspaceSelectionRequired), isNull);
    },
  );

  test(
    'supports legacy ?code= and shiftly://join for authenticated employee and manager',
    () async {
      final intent = SessionRouteIntent();

      intent.remember(
        Uri.parse('shiftly://join?code=XYZ789'),
        SessionStatus.initializing,
      );

      expect(await PendingJoinCodeStore.load(), 'XYZ789');
      expect(
        intent.takeFor(SessionStatus.authenticatedEmployee),
        '/join?invite=XYZ789',
      );

      intent.remember(
        Uri.parse('shiftly://join?invite=MGR111'),
        SessionStatus.loadingCurrentUser,
      );

      expect(
        intent.takeFor(SessionStatus.authenticatedManager),
        '/join?invite=MGR111',
      );
    },
  );

  test(
    'remembers shiftly://join while already authenticated or selecting workspace',
    () async {
      final intent = SessionRouteIntent();
      for (final status in [
        SessionStatus.workspaceSelectionRequired,
        SessionStatus.authenticatedEmployee,
        SessionStatus.authenticatedManager,
      ]) {
        intent.remember(Uri.parse('shiftly://join?code=JOIN99'), status);
        expect(await PendingJoinCodeStore.load(), 'JOIN99');
        expect(intent.takeFor(status), '/join?invite=JOIN99');
        expect(intent.takeFor(status), isNull);
      }
    },
  );
}

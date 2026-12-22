import 'package:shiftly/core/session/session_coordinator_cubit.dart';
import 'package:shiftly/core/session/session_resolution_actions.dart';
import 'package:shiftly/core/session/session_results.dart';
import 'package:shiftly/core/session/session_state.dart';
import 'package:shiftly/core/session/workspace_exit_session.dart';

Future<void> initializeCoordinatorSession(SessionCoordinatorCubit cubit) async {
  cubit.updateState(const SessionState.initializing());
  if (cubit.authentication.currentSession == null) {
    cubit.updateState(
      const SessionState(status: SessionStatus.unauthenticated),
    );
    return;
  }
  await resolveSessionCurrentUser(cubit);
}

Future<void> retryCoordinatorSession(SessionCoordinatorCubit cubit) async {
  if (cubit.authentication.currentSession == null) {
    cubit.updateState(
      const SessionState(status: SessionStatus.unauthenticated),
    );
    return;
  }
  await resolveSessionCurrentUser(cubit);
}

Future<MembershipRefreshResult> refreshCoordinatorMemberships(
  SessionCoordinatorCubit cubit, {
  required String preferredWorkspaceId,
  required String expectedUserId,
}) async {
  if (cubit.authentication.currentSession == null) {
    cubit.updateState(
      const SessionState(status: SessionStatus.unauthenticated),
    );
    return const MembershipRefreshResult.failed();
  }
  await resolveSessionCurrentUser(
    cubit,
    preferredWorkspaceId: preferredWorkspaceId,
  );
  return refreshedMembership(cubit.state, expectedUserId, preferredWorkspaceId);
}

import 'package:shiftly/core/network/short_ttl_cache.dart';
import 'package:shiftly/core/session/offline_session_cache.dart';
import 'package:shiftly/core/session/session_coordinator_cubit.dart';
import 'package:shiftly/core/session/session_sign_out_cleanup.dart';
import 'package:shiftly/core/session/session_state.dart';
import 'package:shiftly/features/auth/domain/entities/current_user.dart';

SessionState sessionWithWorkspaceCode(
  SessionState state,
  String workspaceId,
  String code,
) {
  final user = state.currentUser;
  if (user == null) return state;
  WorkspaceMembership mapM(WorkspaceMembership m) =>
      m.workspace.id != workspaceId
      ? m
      : WorkspaceMembership(
          id: m.id,
          role: m.role,
          status: m.status,
          jobTitle: m.jobTitle,
          joinedAt: m.joinedAt,
          workspace: Workspace(
            id: m.workspace.id,
            name: m.workspace.name,
            code: code,
            timezone: m.workspace.timezone,
          ),
        );
  final active = state.activeMembership;
  return SessionState(
    status: state.status,
    currentUser: CurrentUser(
      id: user.id,
      createdAt: user.createdAt,
      updatedAt: user.updatedAt,
      email: user.email,
      fullName: user.fullName,
      phone: user.phone,
      avatarUrl: user.avatarUrl,
      memberships: user.memberships.map(mapM).toList(growable: false),
    ),
    activeMembership: active == null ? null : mapM(active),
    failure: state.failure,
    verificationEmail: state.verificationEmail,
    resendingVerification: state.resendingVerification,
  );
}

Future<void> performCoordinatorSignOut(
  SessionCoordinatorCubit cubit, {
  Future<void> Function()? beforeSignOut,
}) async {
  cubit.loggingOut = true;
  cubit.hasObservedSession = false;
  cubit.authenticationGeneration += 1;
  cubit.resolutionGeneration += 1;
  cubit.updateState(const SessionState(status: SessionStatus.unauthenticated));
  // Unregister push device while the JWT is still valid before signing out.
  if (beforeSignOut != null) {
    try {
      await beforeSignOut();
    } catch (_) {}
  }
  try {
    await cubit.authentication.signOut();
  } finally {
    try {
      await cubit.workspaceStorage.clear();
    } catch (_) {}
    try {
      await clearOfflineSessionUser();
    } catch (_) {}
    await runSessionSignOutCleanup();
    ShortTtlCache.clearAll();
    cubit.loggingOut = false;
  }
}

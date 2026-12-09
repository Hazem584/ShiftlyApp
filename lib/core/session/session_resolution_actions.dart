import 'package:shiftly/core/error/api_exception.dart';
import 'package:shiftly/core/error/failure.dart';
import 'package:shiftly/core/session/offline_session_cache.dart';
import 'package:shiftly/core/session/session_coordinator_cubit.dart';
import 'package:shiftly/core/session/session_membership_activation.dart';
import 'package:shiftly/core/session/session_state.dart';
import 'package:shiftly/core/session/workspace_membership_policy.dart';
import 'package:shiftly/features/auth/domain/entities/current_user.dart';

export 'session_membership_activation.dart';

Future<void> _applyResolvedUser(
  SessionCoordinatorCubit cubit,
  CurrentUser user,
  int generation,
  String? preferredWorkspaceId,
) async {
  final memberships = activeWorkspaceMemberships(user.memberships);
  final savedId = preferredWorkspaceId ?? await cubit.workspaceStorage.read();
  if (!cubit.resolutionIsCurrent(generation)) return;
  if (memberships.isEmpty) {
    await cubit.workspaceStorage.clear();
    if (!cubit.resolutionIsCurrent(generation)) return;
    cubit.updateState(
      SessionState(
        status: SessionStatus.workspaceSelectionRequired,
        currentUser: user,
      ),
    );
  } else if (memberships.length == 1) {
    await activateSessionMembership(
      cubit,
      user,
      memberships.single,
      resolutionGeneration: generation,
    );
  } else {
    final restored = memberships.where((m) => m.workspace.id == savedId);
    if (restored.length == 1) {
      await activateSessionMembership(
        cubit,
        user,
        restored.single,
        resolutionGeneration: generation,
      );
    } else {
      if (savedId != null) await cubit.workspaceStorage.clear();
      if (!cubit.resolutionIsCurrent(generation)) return;
      cubit.updateState(
        SessionState(
          status: SessionStatus.workspaceSelectionRequired,
          currentUser: user,
        ),
      );
    }
  }
}

Future<void> resolveSessionCurrentUser(
  SessionCoordinatorCubit cubit, {
  String? preferredWorkspaceId,
}) async {
  if (cubit.resolving) return;
  cubit.hasObservedSession = true;
  cubit.resolving = true;
  final generation = ++cubit.resolutionGeneration;
  cubit.updateState(
    const SessionState(status: SessionStatus.loadingCurrentUser),
  );
  try {
    final user = await cubit.repository.loadCurrentUser();
    if (!cubit.resolutionIsCurrent(generation)) return;
    await saveOfflineSessionUser(user);
    await _applyResolvedUser(cubit, user, generation, preferredWorkspaceId);
  } on ApiException catch (error) {
    if (!cubit.resolutionIsCurrent(generation)) return;
    final isOffline =
        error.kind == FailureKind.network || error.kind == FailureKind.timeout;
    if (isOffline) {
      final cached = await readOfflineSessionUser();
      final sessionUserId = cubit.authentication.currentSession?.userId;
      if (cached != null &&
          sessionUserId != null &&
          cached.id == sessionUserId &&
          cubit.resolutionIsCurrent(generation)) {
        await _applyResolvedUser(
          cubit,
          cached,
          generation,
          preferredWorkspaceId,
        );
        return;
      }
    }
    await handleSessionResolutionError(cubit, error);
  } finally {
    cubit.resolving = false;
  }
}

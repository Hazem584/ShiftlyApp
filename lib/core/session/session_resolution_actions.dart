import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/error/api_exception.dart';
import 'package:shiftly/core/error/failure.dart';
import 'package:shiftly/core/security/totp_two_factor_service.dart';
import 'package:shiftly/core/session/offline_session_cache.dart';
import 'package:shiftly/core/session/session_coordinator_cubit.dart';
import 'package:shiftly/core/session/session_membership_activation.dart';
import 'package:shiftly/core/session/session_state.dart';
import 'package:shiftly/core/session/session_user_applier.dart';

export 'session_membership_activation.dart';

Future<void> resolveSessionCurrentUser(
  SessionCoordinatorCubit cubit, {
  String? preferredWorkspaceId,
}) async {
  if (cubit.resolving) return;
  if (getIt.isRegistered<TotpTwoFactorService>() &&
      await getIt<TotpTwoFactorService>().needsVerification()) {
    cubit.hasObservedSession = true;
    cubit.updateState(const SessionState.initializing());
    return;
  }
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
    await applyResolvedSessionUser(
      cubit,
      user,
      generation,
      preferredWorkspaceId,
    );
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
        await applyResolvedSessionUser(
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

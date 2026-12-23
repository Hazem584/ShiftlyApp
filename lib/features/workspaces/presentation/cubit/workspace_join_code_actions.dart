import 'package:shiftly/core/session/session_coordinator.dart';
import 'package:shiftly/features/workspaces/domain/repositories/workspace_join_code_repository.dart';
import 'package:shiftly/features/workspaces/domain/repositories/workspace_repository.dart';
import 'package:shiftly/features/workspaces/presentation/cubit/workspaces_state.dart';
import 'package:shiftly/features/workspaces/presentation/cubit/workspaces_tracker.dart';

Future<bool> joinWorkspaceByCodeAction(
  WorkspacesTracker t,
  WorkspaceRepository repository,
  String code,
  String? jobTitle,
  Future<MembershipRefreshResult> Function(String, String) onRefresh,
  WorkspacesState Function() getState,
  void Function(WorkspacesState) emit,
  bool Function() isClosed,
) async {
  final user = t.userId, gen = t.generation;
  if (user == null ||
      t.anyMutationInFlight ||
      repository is! WorkspaceJoinCodeRepository) {
    return false;
  }
  t.acceptInFlight = true;
  emit(getState().copyWith(accepting: true, clearFailure: true));
  try {
    final ws = await (repository as WorkspaceJoinCodeRepository)
        .joinWorkspaceByCode(code, jobTitle: jobTitle);
    if (!t.current(isClosed(), user, gen)) return false;
    return await t.refreshMembership(
      expectedUser: user,
      workspaceId: ws.id,
      isClosed: isClosed,
      refresh: onRefresh,
    );
  } catch (e) {
    if (!isClosed() && t.userId == user) {
      emit(
        getState().copyWith(accepting: false, failure: workspacesFailure(e)),
      );
    }
    return false;
  } finally {
    t.acceptInFlight = false;
    if (!isClosed() && getState().accepting) {
      emit(getState().copyWith(accepting: false));
    }
  }
}

Future<String?> rotateWorkspaceCodeAction(
  WorkspacesTracker t,
  WorkspaceRepository repository,
  String workspaceId,
  Future<MembershipRefreshResult> Function(String, String) onRefresh,
  WorkspacesState Function() getState,
  void Function(WorkspacesState) emit,
  bool Function() isClosed,
) async {
  final user = t.userId, gen = t.generation;
  if (user == null || repository is! WorkspaceJoinCodeRepository) return null;
  try {
    final nextCode = await (repository as WorkspaceJoinCodeRepository)
        .rotateWorkspaceCode(workspaceId);
    if (!t.current(isClosed(), user, gen)) return nextCode;
    final updated = getState().workspaces
        .map(
          (w) => w.id == workspaceId
              ? WorkspaceRecord(
                  id: w.id,
                  name: w.name,
                  code: nextCode,
                  timezone: w.timezone,
                  role: w.role,
                  status: w.status,
                )
              : w,
        )
        .toList(growable: false);
    emit(getState().copyWith(workspaces: updated));
    return nextCode;
  } catch (e) {
    if (!isClosed() && t.userId == user) {
      emit(getState().copyWith(failure: workspacesFailure(e)));
    }
    return null;
  }
}

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/features/rbac/domain/entities/evaluated_access.dart';
import 'package:shiftly/features/rbac/domain/repositories/rbac_repository.dart';

import 'rbac_access_state.dart';

class RbacAccessCubit extends Cubit<RbacAccessState> {
  RbacAccessCubit(this._repository) : super(const RbacAccessState());

  final RbacRepository? _repository;
  int _generation = 0;
  bool _lastManagerFallback = false;

  Future<void> bindWorkspace(
    String? workspaceId, {
    required bool isManagerFallback,
    bool force = false,
  }) async {
    if (workspaceId == null || workspaceId.isEmpty) {
      _generation++;
      _lastManagerFallback = false;
      emit(const RbacAccessState());
      return;
    }
    if (!force &&
        workspaceId == state.workspaceId &&
        isManagerFallback == _lastManagerFallback) {
      return;
    }
    _lastManagerFallback = isManagerFallback;
    final gen = ++_generation;
    final fallback = isManagerFallback
        ? const EvaluatedAccess.managerFallback()
        : const EvaluatedAccess.empty();

    emit(
      RbacAccessState(
        workspaceId: workspaceId,
        loading: _repository != null,
        access: fallback,
      ),
    );
    if (_repository == null) return;
    try {
      final fetched = await _repository.getMyAccess(workspaceId);
      if (isClosed || gen != _generation) return;
      emit(RbacAccessState(workspaceId: workspaceId, access: fetched));
    } catch (error) {
      if (isClosed || gen != _generation) return;
      emit(
        state.copyWith(
          loading: false,
          error: error.toString(),
        ),
      );
    }
  }

  Future<void> refresh() => bindWorkspace(
    state.workspaceId,
    isManagerFallback: _lastManagerFallback,
    force: true,
  );
}

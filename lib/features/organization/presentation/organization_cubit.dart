import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/error/api_result.dart';
import 'package:shiftly/core/error/failure.dart';
import 'package:shiftly/features/organization/domain/organization_models.dart';
import 'package:shiftly/features/organization/domain/organization_repository.dart';
import 'package:shiftly/features/organization/domain/organization_use_cases.dart';

import 'organization_state.dart';

class OrganizationCubit extends Cubit<OrganizationState> {
  OrganizationCubit(this._actions) : super(const OrganizationLoading());
  final OrganizationUseCases _actions;
  String? _workspace, _member;
  int _generation = 0, _request = 0;
  int get generation => _generation;
  String? get workspaceId => _workspace;
  void bind(String? workspace, String? member) {
    if (_workspace == workspace && _member == member) return;
    _workspace = workspace;
    _member = member;
    _generation++;
    emit(const OrganizationLoading());
    if (workspace != null && member != null) load();
  }

  Future<void> load() async {
    final w = _workspace, g = _generation, r = ++_request;
    if (w == null || _member == null || isClosed) return;
    final result = await _actions.load(w);
    if (isClosed || g != _generation || r != _request) return;
    switch (result) {
      case ApiSuccess(:final value):
        emit(OrganizationLoaded(value, value.configuration));
      case ApiFailure(:final failure):
        emit(OrganizationFailed(failure));
    }
  }

  void _edit(
    OrganizationConfiguration Function(OrganizationConfiguration) action,
  ) {
    final s = state;
    if (isClosed ||
        s is! OrganizationLoaded ||
        !s.snapshot.canManage ||
        s.saving) {
      return;
    }
    emit(OrganizationLoaded(s.snapshot, action(s.draft), dirty: true));
  }

  void department(
    String? id,
    String name,
    String? parent,
    List<String> members,
  ) => _edit((d) => _actions.department(d, id, name, parent, members));
  void role(String? id, String name, List<String> permissions) =>
      _edit((d) => _actions.role(d, id, name, permissions));
  void grant(
    String? id,
    String member,
    String role,
    String? department,
    bool descendants,
  ) => _edit(
    (d) => _actions.grant(d, id, member, role, department, descendants),
  );
  void revoke(String id) => _edit((d) => d.withoutGrant(id));
  Future<void> save() async {
    final s = state, w = _workspace, g = _generation;
    if (s is! OrganizationLoaded || s.saving || !s.dirty || w == null) return;
    emit(OrganizationLoaded(s.snapshot, s.draft, dirty: true, saving: true));
    final result = await _actions.save(w, s.snapshot, s.draft);
    if (isClosed || g != _generation) return;
    switch (result) {
      case ApiFailure(:final failure):
        emit(
          OrganizationLoaded(
            s.snapshot,
            s.draft,
            dirty: true,
            failure: failure,
          ),
        );
      case ApiSuccess(:final value):
        final snapshot = OrganizationSnapshot(
          revision: value,
          actorId: s.snapshot.actorId,
          canManage: s.snapshot.canManage,
          configuration: s.draft,
          people: s.snapshot.people,
          permissionCatalog: s.snapshot.permissionCatalog,
        );
        emit(
          OrganizationLoaded(snapshot, s.draft, notice: 'Organization saved'),
        );
    }
  }

  List<String> sections(OrganizationPerson person) => _actions.sections(person);
  bool mayReview(OrganizationPerson person, OrganizationEntry entry) =>
      state is OrganizationLoaded &&
      _actions.mayReview((state as OrganizationLoaded).snapshot, person, entry);
  Future<ApiResult<List<OrganizationEntry>>> entries(
    String member,
    String section,
    int page,
  ) async {
    final w = _workspace, g = _generation;
    if (w == null) {
      return const ApiFailure(Failure(message: 'Workspace unavailable'));
    }
    final result = await _actions.entries(w, member, section, page);
    return isClosed || g != _generation
        ? const ApiFailure(Failure(message: 'Workspace changed'))
        : result;
  }

  Future<ApiResult<void>> review(
    OrganizationPerson person,
    OrganizationEntry entry,
    bool approve,
    String? reason,
  ) async {
    final s = state, w = _workspace, g = _generation;
    if (s is! OrganizationLoaded || w == null || s.saving) {
      return const ApiFailure(Failure(message: 'Workspace unavailable'));
    }
    emit(OrganizationLoaded(s.snapshot, s.draft, dirty: s.dirty, saving: true));
    final result = await _actions.review(
      w,
      s.snapshot,
      person,
      entry,
      approve,
      reason,
    );
    if (isClosed || g != _generation) {
      return const ApiFailure(Failure(message: 'Workspace changed'));
    }
    emit(OrganizationLoaded(s.snapshot, s.draft, dirty: s.dirty));
    return result;
  }

  Future<ApiResult<void>> createChat(
    String name,
    String kind,
    String? department,
    List<String> members,
    bool allHistory,
  ) async {
    final s = state, w = _workspace, g = _generation;
    if (s is! OrganizationLoaded || w == null || s.saving || s.dirty) {
      return const ApiFailure(
        Failure(message: 'Save organization changes first'),
      );
    }
    emit(OrganizationLoaded(s.snapshot, s.draft, saving: true));
    final result = await _actions.createChat(
      w,
      name,
      kind,
      department,
      members,
      allHistory,
    );
    if (isClosed || g != _generation) {
      return const ApiFailure(Failure(message: 'Workspace changed'));
    }
    emit(OrganizationLoaded(s.snapshot, s.draft));
    return result;
  }

  @override
  Future<void> close() {
    _workspace = null;
    _member = null;
    _generation++;
    return super.close();
  }
}

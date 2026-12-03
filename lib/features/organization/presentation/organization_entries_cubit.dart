import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/error/api_result.dart';
import 'package:shiftly/core/error/failure.dart';
import 'package:shiftly/features/organization/domain/organization_command.dart';
import 'package:shiftly/features/organization/domain/organization_models.dart';
import 'package:shiftly/features/organization/domain/organization_repository.dart';
import 'package:shiftly/features/organization/domain/organization_use_cases.dart';

class OrganizationEntriesState {
  const OrganizationEntriesState({
    this.entries = const [],
    this.loading = false,
    this.busy = false,
    this.page = 1,
    this.failure,
    this.section = '',
    this.hasMore = false,
  });
  final List<OrganizationEntry> entries;
  final bool loading, busy, hasMore;
  final int page;
  final Failure? failure;
  final String section;
}

class OrganizationEntriesCubit extends Cubit<OrganizationEntriesState> {
  OrganizationEntriesCubit(this._actions)
    : super(const OrganizationEntriesState());
  final OrganizationUseCases _actions;
  bool canSubmit(String section) => _actions.canSubmit(_person, section);
  Future<ApiResult<List<OrganizationTemplate>>> templates() async {
    final w = _workspace, g = _generation;
    if (w == null) {
      return const ApiFailure(Failure(message: 'Workspace unavailable'));
    }
    final result = await _actions.templates(w, _person.id);
    return isClosed || g != _generation
        ? const ApiFailure(Failure(message: 'Workspace changed'))
        : result;
  }

  Future<ApiResult<void>> submit(OrganizationCommand command) async {
    final w = _workspace, g = _generation, s = state;
    if (w == null || s.busy || s.loading) {
      return const ApiFailure(Failure(message: 'Workspace unavailable'));
    }
    emit(
      OrganizationEntriesState(
        section: s.section,
        entries: s.entries,
        busy: true,
        page: s.page,
      ),
    );
    final result = await _actions.submit(w, _snapshot, _person, command);
    if (isClosed || g != _generation) {
      return const ApiFailure(Failure(message: 'Workspace changed'));
    }
    emit(
      OrganizationEntriesState(
        section: s.section,
        entries: s.entries,
        page: s.page,
      ),
    );
    if (result is ApiSuccess<void>) await load();
    return result;
  }

  late OrganizationSnapshot _snapshot;
  late OrganizationPerson _person;
  String? _workspace;
  int _generation = 0, _request = 0;
  List<String> get sections => _actions.sections(_person);
  void bind(
    String workspace,
    OrganizationSnapshot snapshot,
    OrganizationPerson person,
  ) {
    _workspace = workspace;
    _snapshot = snapshot;
    _person = person;
    _generation++;
    final available = sections;
    emit(OrganizationEntriesState(section: available.firstOrNull ?? ''));
    if (available.isNotEmpty) load();
  }

  void invalidate() {
    _workspace = null;
    _generation++;
    emit(const OrganizationEntriesState());
  }

  Future<void> select(String section) async {
    if (state.busy || state.loading || !sections.contains(section)) return;
    emit(OrganizationEntriesState(section: section));
    await load();
  }

  Future<void> load({bool more = false}) async {
    final w = _workspace, g = _generation, s = state;
    if (w == null ||
        s.loading ||
        s.busy ||
        s.section.isEmpty ||
        more && !s.hasMore) {
      return;
    }
    final r = ++_request;
    final page = more ? s.page + 1 : 1;
    emit(
      OrganizationEntriesState(
        section: s.section,
        entries: more ? s.entries : const [],
        loading: true,
        page: s.page,
      ),
    );
    final result = await _actions.entries(w, _person.id, s.section, page);
    if (isClosed || g != _generation || r != _request) return;
    switch (result) {
      case ApiSuccess(:final value):
        emit(
          OrganizationEntriesState(
            section: s.section,
            entries: List.unmodifiable([if (more) ...s.entries, ...value]),
            page: page,
            hasMore: value.length == 20,
          ),
        );
      case ApiFailure(:final failure):
        emit(OrganizationEntriesState(section: s.section, failure: failure));
    }
  }

  bool mayReview(OrganizationEntry entry) =>
      _actions.mayReview(_snapshot, _person, entry);
  Future<void> review(
    OrganizationEntry entry,
    bool approve,
    String? reason,
  ) async {
    final w = _workspace, g = _generation, s = state;
    if (w == null || s.busy || s.loading) return;
    emit(
      OrganizationEntriesState(
        section: s.section,
        entries: s.entries,
        page: s.page,
        busy: true,
        hasMore: s.hasMore,
      ),
    );
    final result = await _actions.review(
      w,
      _snapshot,
      _person,
      entry,
      approve,
      reason,
    );
    if (isClosed || g != _generation) return;
    if (result case ApiFailure(:final failure)) {
      emit(
        OrganizationEntriesState(
          section: s.section,
          entries: failure.kind == FailureKind.authorization
              ? const []
              : s.entries,
          page: s.page,
          failure: failure,
          hasMore: s.hasMore,
        ),
      );
      return;
    }
    emit(OrganizationEntriesState(section: s.section));
    await load();
  }

  @override
  Future<void> close() {
    _workspace = null;
    _generation++;
    return super.close();
  }
}

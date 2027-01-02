import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/session/feature_scope.dart';
import 'package:shiftly/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:shiftly/features/dashboard/presentation/cubit/dashboard_state.dart';

export 'dashboard_state.dart';

class DashboardCubit extends Cubit<DashboardState> {
  DashboardCubit(this._repository) : super(const DashboardLoading());

  final DashboardRepository _repository;
  DashboardRepository get repository => _repository;
  FeatureSessionScope? _scope;
  var _generation = 0;
  Completer<void>? _inFlight;
  var _queuedRefresh = false;

  FeatureSessionScope? get scope => _scope;

  void bindSession(FeatureSessionScope? scope) {
    final authorized = scope?.isManager == true || scope?.isEmployee == true
        ? scope
        : null;
    if (_scope == authorized) return;
    _scope = authorized;
    _generation += 1;
    _inFlight = null;
    _queuedRefresh = false;
    emit(const DashboardLoading());
    if (authorized != null) unawaited(load());
  }

  Future<void> load({bool refresh = false, bool background = false}) async {
    final scope = _scope;
    if (scope == null) return;
    final running = _inFlight;
    if (running != null) {
      if (background) _queuedRefresh = true;
      return running.future;
    }
    final done = Completer<void>();
    _inFlight = done;
    final generation = _generation;
    final previous = state;
    if (previous case DashboardLoaded()) {
      emit(previous.copyWith(refreshing: !background, clearFailure: true));
    } else {
      emit(const DashboardLoading());
    }
    try {
      final data = scope.isManager
          ? await _repository.getManagerDashboard(scope.workspaceId)
          : await _repository.getEmployeeDashboard(scope.workspaceId);
      if (!_current(scope, generation)) return;
      validateDashboardData(scope, data);
      emit(DashboardLoaded(data: data));
    } catch (error) {
      if (!_current(scope, generation)) return;
      final failure = dashboardFailure(error);
      if (previous case DashboardLoaded()) {
        emit(previous.copyWith(refreshing: false, failure: failure));
      } else {
        emit(DashboardError(failure));
      }
    } finally {
      done.complete();
      if (_current(scope, generation)) {
        _inFlight = null;
        if (_queuedRefresh) {
          _queuedRefresh = false;
          unawaited(load(background: true));
        }
      }
    }
  }

  void invalidate() => unawaited(load(background: true));

  bool _current(FeatureSessionScope scope, int generation) =>
      !isClosed && _scope == scope && _generation == generation;
}

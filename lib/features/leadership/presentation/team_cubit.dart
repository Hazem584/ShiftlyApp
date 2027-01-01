import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/team_data.dart';
import '../domain/team_repository.dart';
import 'team_state.dart';

class TeamCubit extends Cubit<TeamState> {
  TeamCubit(this.repo) : super(const TeamState());
  final TeamRepository repo;
  Timer? timer;
  int _epoch = 0;
  bool _checking = false;
  void start() {
    unawaited(refresh());
    timer = Timer.periodic(const Duration(seconds: 45), (_) => refresh());
  }

  void personal() {
    if (state.busy) return;
    _epoch++;
    emit(TeamState(allowed: state.allowed));
  }

  Future<void> refresh() async {
    if (isClosed || state.busy || _checking) return;
    _checking = true;
    final token = _epoch;
    try {
      final ok = await repo.access();
      if (token != _epoch || isClosed) return;
      if (!ok) {
        emit(const TeamState());
        return;
      }
      if (!state.manage) {
        if (!state.allowed) emit(const TeamState(allowed: true));
        return;
      }
      await load(page: state.team?.page ?? 1, unit: state.unit, silent: true);
    } catch (_) {
      if (!isClosed && token == _epoch) {
        emit(
          TeamState(allowed: state.allowed, manage: state.manage, failed: true),
        );
      }
    } finally {
      _checking = false;
    }
  }

  Future<void> load({int page = 1, String? unit, bool silent = false}) async {
    if (isClosed || !state.allowed || state.busy) return;
    final token = ++_epoch;
    if (!silent) {
      emit(TeamState(allowed: true, manage: true, busy: true, unit: unit));
    }
    try {
      final data = await repo.roster(page, unit);
      if (token == _epoch && !isClosed) {
        emit(TeamState(allowed: true, manage: true, team: data, unit: unit));
      }
    } catch (_) {
      if (token == _epoch && !isClosed) {
        emit(TeamState(allowed: true, manage: true, failed: true, unit: unit));
      }
    }
  }

  Future<List<String>> submit(List<(Data, String, Data)> jobs) async {
    if (isClosed || state.busy || !state.manage) return [];
    _epoch++;
    final snapshot = state;
    emit(state.working());
    final failed = <String>[];
    for (final (person, path, body) in jobs) {
      if (isClosed) break;
      try {
        await repo.action(person['id'], path, body);
      } catch (_) {
        failed.add(person['name'] ?? '—');
      }
    }
    if (!isClosed) {
      emit(snapshot);
      await load(page: snapshot.team?.page ?? 1, unit: snapshot.unit);
    }
    return failed;
  }

  @override
  Future<void> close() {
    timer?.cancel();
    _epoch++;
    return super.close();
  }
}

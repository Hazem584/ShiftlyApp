import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/features/attendance/domain/repositories/attendance_calendar_repository.dart';

import '../../domain/repositories/team_tools.dart';
import '../../domain/team_month.dart';
import 'month_view.dart';

export '../../domain/repositories/team_tools.dart';
export '../../domain/team_month.dart';
export 'month_view.dart';

class TeamMonthCubit extends Cubit<MonthView> {
  TeamMonthCubit(
    this.repo,
    this.api,
    this.ws,
    this.id,
    this.timezone,
    DateTime month,
  ) : super(emptyMonth(month));
  final AttendanceCalendarRepository repo;
  final TeamTools api;
  final String ws, id, timezone;
  int generation = 0;
  Future<MonthStats> _read(DateTime m) async => teamMonth(
    await repo.loadMonth(
      workspaceId: ws,
      timezone: timezone,
      year: m.year,
      month: m.month,
    ),
    id,
  );
  Future<void> load([int delta = 0]) async {
    final key = ++generation;
    final month = DateTime.utc(state.month.year, state.month.month + delta);
    emit(emptyMonth(month, busy: true));
    try {
      final (current, prior, info) = await (
        _read(month),
        _read(DateTime.utc(month.year, month.month - 1)),
        api.insights(ws, id, month.toIso8601String().substring(0, 7)),
      ).wait;
      if (!isClosed && generation == key) {
        emit((
          month: month,
          current: current,
          prior: prior,
          info: info,
          failed: false,
          busy: false,
        ));
      }
    } catch (_) {
      if (!isClosed && generation == key) {
        emit(emptyMonth(month, failed: true));
      }
    }
  }

  Future<bool> save(String text) async {
    if (isClosed || state.busy || state.info == null || text.trim().isEmpty) {
      return false;
    }
    final s = state;
    emit((
      month: s.month,
      current: s.current,
      prior: s.prior,
      info: s.info,
      failed: false,
      busy: true,
    ));
    try {
      final note = await api.addNote(ws, id, text.trim());
      if (isClosed) return false;
      emit((
        month: s.month,
        current: s.current,
        prior: s.prior,
        info: {
          ...s.info!,
          'notes': [note, ...s.info!['notes']],
        },
        failed: false,
        busy: false,
      ));
      return true;
    } catch (_) {
      if (!isClosed) emit(s);
      return false;
    }
  }
}

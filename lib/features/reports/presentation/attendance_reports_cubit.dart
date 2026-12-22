import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/error/api_exception.dart';
import 'package:shiftly/core/error/failure.dart';
import 'package:shiftly/core/session/feature_scope.dart';
import 'package:shiftly/core/utils/workspace_time.dart';
import 'package:shiftly/features/reports/domain/attendance_report.dart';
import 'package:shiftly/features/reports/presentation/attendance_reports_state.dart';

export 'package:shiftly/features/reports/presentation/attendance_reports_state.dart';

class AttendanceReportsCubit extends Cubit<AttendanceReportsState> {
  AttendanceReportsCubit(this._repository, {DateTime Function()? now})
    : _now = now ?? DateTime.now,
      super(const AttendanceReportsState());

  final AttendanceReportRepository _repository;
  final DateTime Function() _now;
  FeatureSessionScope? _scope;
  var _request = 0;

  void bindSession(FeatureSessionScope? scope) {
    final authorized = scope?.isManager == true ? scope : null;
    if (_scope == authorized) return;
    _scope = authorized;
    _request++;
    emit(const AttendanceReportsState());
  }

  Future<void> open() => state.range == null ? load() : Future.value();

  Future<void> load({ReportRange? range, ReportPeriod? period}) async {
    final scope = _scope;
    if (scope == null || isClosed) return;
    final chosenPeriod = period ?? state.period;
    final chosenRange = range ?? state.range ?? _defaultRange(chosenPeriod);
    if (state.isLoadingRange(chosenPeriod, chosenRange)) return;
    final request = ++_request, empId = state.employeeId;
    emit(state.pending(chosenRange, chosenPeriod));
    bool current() => !isClosed && _scope == scope && _request == request;
    try {
      final report = await _repository.load(
        workspaceId: scope.workspaceId,
        workspaceName: scope.workspaceName,
        timezone: scope.timezone,
        range: chosenRange,
        isCurrent: current,
      );
      if (!current()) return;
      validateAttendanceReportScope(report, scope, chosenRange);
      emit(state.loaded(report));
    } catch (error) {
      if (!current()) return;
      emit(
        AttendanceReportsState(
          range: chosenRange,
          period: chosenPeriod,
          employeeId: empId,
          failure: error is ApiException
              ? error.toFailure()
              : const Failure(message: 'Unable to load attendance report.'),
        ),
      );
    }
  }

  ReportRange _defaultRange(ReportPeriod period) => ReportRange.forPeriod(
    period,
    WorkspaceTime.inWorkspace(_now(), _scope!.timezone),
  );

  Future<void> selectPeriod(ReportPeriod period) async {
    if (_scope == null || period == ReportPeriod.custom) return;
    final target = _defaultRange(period);
    if (state.showsPeriod(period, target)) return;
    await load(period: period, range: target);
  }

  Future<void> move(int direction) async {
    final range = state.range;
    if (range != null) await load(range: range.move(state.period, direction));
  }

  void selectEmployee(String? id) {
    if (state.employeeId == id || !state.acceptsEmployee(id)) return;
    emit(state.copyWithEmployee(id));
  }

  void invalidate() {
    if (_scope != null && state.range != null) {
      _request++;
      emit(state.invalidated());
    }
  }

  bool canExport(AttendanceReport report) =>
      !isClosed &&
      !state.loading &&
      _scope?.isManager == true &&
      identical(state.report, report);
}

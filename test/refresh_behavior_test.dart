import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:shiftly/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:shiftly/features/reports/domain/attendance_report.dart';
import 'package:shiftly/features/reports/presentation/attendance_reports_cubit.dart';

import 'support/report_fixtures.dart';

class _Pending implements DashboardRepository, AttendanceReportRepository {
  final manager = Completer<ManagerDashboardData>();
  int calls = 0;
  final reports = <Completer<AttendanceReport>>[];
  @override
  Future<ManagerDashboardData> getManagerDashboard(String workspaceId) {
    calls++;
    return manager.future;
  }

  @override
  Future<EmployeeDashboardData> getEmployeeDashboard(String workspaceId) =>
      throw UnimplementedError();
  @override
  Future<LaborRadarData?> getLaborRadar(String workspaceId) async => null;
  @override
  Future<List<AnomalyRadarItem>> getAnomalyRadar(String workspaceId) async =>
      const [];
  @override
  Future<CopilotReply> askCopilot(
    String workspaceId,
    String question, {
    String locale = 'en',
    List<({bool user, String text})> history = const [],
  }) async => const CopilotReply(answer: '', intent: 'SUMMARY');
  @override
  Future<AttendanceReport> load({
    required String workspaceId,
    required String workspaceName,
    required String timezone,
    required ReportRange range,
    required bool Function() isCurrent,
  }) {
    reports.add(Completer<AttendanceReport>());
    return reports.last.future;
  }
}

void main() {
  test('concurrent dashboard refresh waits for a single request', () async {
    final repo = _Pending();
    final cubit = DashboardCubit(repo)..bindSession(reportScope);
    addTearDown(cubit.close);
    bool finished = false;
    final refresh = cubit.load(refresh: true).then((_) {
      finished = true;
    });
    await Future<void>.delayed(Duration.zero);
    expect(finished, isFalse);
    repo.manager.completeError(Exception('offline'));
    await refresh;
    expect(repo.calls, 1);
    expect(cubit.state, isA<DashboardError>());
  });

  test(
    'reports stay visible only within the current period and session',
    () async {
      final repo = _Pending();
      final cubit = AttendanceReportsCubit(repo)..bindSession(reportScope);
      addTearDown(cubit.close);
      final first = cubit.load(range: reportRange);
      final report = fixtureReport();
      repo.reports.single.complete(report);
      await first;
      final refresh = cubit.load();
      expect(cubit.state.report, same(report));
      expect(cubit.canExport(report), isFalse);
      final next = cubit.move(1);
      expect(cubit.state.report, isNull);
      repo.reports[1].complete(report);
      await refresh;
      expect(cubit.state.report, isNull);
      cubit.bindSession(null);
      repo.reports.last.complete(report);
      await next;
      expect(cubit.state.report, isNull);
    },
  );
}

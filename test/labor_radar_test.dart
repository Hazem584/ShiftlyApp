import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:shiftly/features/manager_experience/presentation/manager_labor_radar_card.dart';

class _FakeDashboardRepo implements DashboardRepository {
  _FakeDashboardRepo(this.radar);
  final LaborRadarData? radar;

  @override
  Future<LaborRadarData?> getLaborRadar(String workspaceId) async => radar;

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
  Future<EmployeeDashboardData> getEmployeeDashboard(String workspaceId) =>
      throw UnimplementedError();

  @override
  Future<ManagerDashboardData> getManagerDashboard(String workspaceId) =>
      throw UnimplementedError();
}

void main() {
  test('parses LaborRadarData JSON payload', () {
    final data = LaborRadarData.fromJson({
      'currency': 'EGP',
      'todayLaborCost': 1500.5,
      'activeHeadcount': 4,
      'todayOvertimeMinutes': 30,
      'todayOvertimeCost': 25,
      'thisWeekCost': 9000,
      'lastWeekCost': 8000,
      'weekDeltaPercent': 12.5,
      'overtimeAlerts': [
        {
          'membershipId': 'm1',
          'fullName': 'Omar',
          'status': 'IN_OVERTIME',
          'minutesRemaining': -15,
          'overtimeMinutesSoFar': 15,
          'projectedExtraHourCost': 50,
        },
      ],
    });
    expect(data.todayLaborCost, 1500.5);
    expect(data.activeHeadcount, 4);
    expect(data.weekDeltaPercent, 12.5);
    expect(data.overtimeAlerts.single.isInOvertime, isTrue);
  });

  testWidgets('ManagerLaborRadarCard renders live cost and overtime alert', (
    tester,
  ) async {
    await initializeDateFormatting('en');
    const radar = LaborRadarData(
      currency: 'EGP',
      todayLaborCost: 2450,
      activeHeadcount: 5,
      todayOvertimeMinutes: 20,
      todayOvertimeCost: 30,
      thisWeekCost: 11000,
      lastWeekCost: 10000,
      weekDeltaPercent: 10,
      overtimeAlerts: [
        LaborRadarAlert(
          membershipId: 'm1',
          fullName: 'Ahmed Ali',
          status: 'IN_OVERTIME',
          minutesRemaining: -20,
          overtimeMinutesSoFar: 20,
          projectedExtraHourCost: 60,
        ),
      ],
    );
    await tester.pumpWidget(
      RepositoryProvider<DashboardRepository>.value(
        value: _FakeDashboardRepo(radar),
        child: MaterialApp(
          theme: ThemeData.light(),
          localizationsDelegates: const [AppLocalizations.delegate],
          home: const Scaffold(body: ManagerLaborRadarCard(workspaceId: 'w-1')),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(find.byKey(const Key('manager-labor-radar-card')), findsOneWidget);
    expect(find.text('Ahmed Ali'), findsOneWidget);
    expect(find.textContaining('10.0%'), findsOneWidget);
    expect(find.textContaining('In overtime +20m'), findsOneWidget);
  });
}

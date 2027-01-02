import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:shiftly/features/manager_experience/presentation/manager_anomaly_radar_card.dart';

class _FakeAnomalyRepo implements DashboardRepository {
  _FakeAnomalyRepo(this.items);
  final List<AnomalyRadarItem> items;

  @override
  Future<List<AnomalyRadarItem>> getAnomalyRadar(String workspaceId) async =>
      items;

  @override
  Future<LaborRadarData?> getLaborRadar(String workspaceId) async => null;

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
  test('parses AnomalyRadarItem JSON payload', () {
    final item = AnomalyRadarItem.fromJson({
      'id': 'fraud:m1',
      'kind': 'FRAUD_FLAGS_DETECTED',
      'severity': 'HIGH',
      'title': 'Suspicious clock-in flags',
      'detail': 'Ahmed · 2 flagged check-ins in 30 days',
      'employeeName': 'Ahmed',
      'membershipId': 'm1',
    });
    expect(item.isHigh, isTrue);
    expect(item.title, 'Suspicious clock-in flags');
  });

  testWidgets('ManagerAnomalyRadarCard hides when empty and renders alerts', (
    tester,
  ) async {
    await tester.pumpWidget(
      RepositoryProvider<DashboardRepository>.value(
        value: _FakeAnomalyRepo(const []),
        child: const MaterialApp(
          localizationsDelegates: [AppLocalizations.delegate],
          home: Scaffold(body: ManagerAnomalyRadarCard(workspaceId: 'w-1')),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(find.byKey(const Key('manager-anomaly-radar-card')), findsNothing);

    const items = [
      AnomalyRadarItem(
        id: 'late:m1:Friday',
        kind: 'REPEATED_WEEKDAY_LATE',
        severity: 'MEDIUM',
        title: 'Repeated late pattern',
        detail: 'Sara · late 3× on Friday (avg 25m)',
      ),
    ];
    await tester.pumpWidget(
      RepositoryProvider<DashboardRepository>.value(
        value: _FakeAnomalyRepo(items),
        child: const MaterialApp(
          localizationsDelegates: [AppLocalizations.delegate],
          home: Scaffold(
            body: ManagerAnomalyRadarCard(workspaceId: 'w-1', refreshToken: 2),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(find.byKey(const Key('manager-anomaly-radar-card')), findsOneWidget);
    expect(find.text('Repeated late pattern'), findsOneWidget);
    expect(find.text('Sara · late 3× on Friday (avg 25m)'), findsOneWidget);
  });
}

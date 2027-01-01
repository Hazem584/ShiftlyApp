import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:shiftly/features/manager_experience/presentation/manager_copilot_sheet.dart';

class _FakeCopilotRepo implements DashboardRepository {
  String? lastQuestion;

  @override
  Future<CopilotReply> askCopilot(
    String workspaceId,
    String question, {
    String locale = 'en',
  }) async {
    lastQuestion = question;
    return const CopilotReply(
      answer: 'Today labor cost is 2400 EGP.',
      intent: 'LABOR_COST',
      highlights: [(label: 'Today cost', value: '2400 EGP')],
    );
  }

  @override
  Future<List<AnomalyRadarItem>> getAnomalyRadar(String workspaceId) async =>
      const [];

  @override
  Future<LaborRadarData?> getLaborRadar(String workspaceId) async => null;

  @override
  Future<EmployeeDashboardData> getEmployeeDashboard(String workspaceId) =>
      throw UnimplementedError();

  @override
  Future<ManagerDashboardData> getManagerDashboard(String workspaceId) =>
      throw UnimplementedError();
}

void main() {
  test('parses CopilotReply JSON payload', () {
    final reply = CopilotReply.fromJson({
      'answer': 'Top late employee is Sara.',
      'intent': 'TOP_LATE',
      'highlights': [
        {'label': 'Sara', 'value': '4x'},
      ],
      'suggestions': ['Next question'],
      'usedAiModel': false,
    });
    expect(reply.intent, 'TOP_LATE');
    expect(reply.highlights.single.label, 'Sara');
    expect(reply.suggestions.single, 'Next question');
  });

  testWidgets('ManagerCopilotSheet submits question and displays highlights', (
    tester,
  ) async {
    final repo = _FakeCopilotRepo();
    await tester.pumpWidget(
      RepositoryProvider<DashboardRepository>.value(
        value: repo,
        child: const MaterialApp(
          localizationsDelegates: [AppLocalizations.delegate],
          home: Scaffold(body: ManagerCopilotSheet(workspaceId: 'w-1')),
        ),
      ),
    );
    await tester.enterText(
      find.byKey(const Key('copilot-input')),
      'What is today cost?',
    );
    await tester.tap(find.byKey(const Key('copilot-send')));
    await tester.pumpAndSettle();
    expect(repo.lastQuestion, 'What is today cost?');
    expect(find.text('Today labor cost is 2400 EGP.'), findsOneWidget);
    expect(find.text('Today cost: 2400 EGP'), findsOneWidget);
  });
}

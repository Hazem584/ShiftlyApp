import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:shiftly/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:shiftly/features/manager_experience/presentation/manager_copilot_entry_card.dart';
import 'package:shiftly/features/manager_experience/presentation/manager_copilot_sheet.dart';

class _FakeCopilotRepo implements DashboardRepository {
  String? lastQuestion;
  List<({bool user, String text})> lastHistory = const [];

  @override
  Future<CopilotReply> askCopilot(
    String workspaceId,
    String question, {
    String locale = 'en',
    List<({bool user, String text})> history = const [],
  }) async {
    lastQuestion = question;
    lastHistory = history;
    return const CopilotReply(
      answer: 'Today labor cost is 2400 EGP.',
      intent: 'LABOR_COST',
      highlights: [(label: 'Today cost', value: '2400 EGP')],
      suggestions: ['Who was late?'],
      usedAiModel: true,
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
      'usedAiModel': true,
    });
    expect(reply.intent, 'TOP_LATE');
    expect(reply.usedAiModel, isTrue);
    expect(reply.highlights.single.label, 'Sara');
    expect(reply.suggestions.single, 'Next question');
  });

  testWidgets('ManagerCopilotSheet shows Gemini badge and forwards history', (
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
    expect(find.text('✨ Gemini AI'), findsOneWidget);
    expect(find.text('Today cost: 2400 EGP'), findsOneWidget);
    await tester.tap(find.text('Who was late?'));
    await tester.pumpAndSettle();
    expect(repo.lastQuestion, 'Who was late?');
    expect(repo.lastHistory, hasLength(2));
  });

  testWidgets(
    'ManagerCopilotEntryCard opens sheet via DashboardCubit fallback',
    (tester) async {
      final cubit = DashboardCubit(_FakeCopilotRepo());
      addTearDown(cubit.close);
      await tester.pumpWidget(
        BlocProvider<DashboardCubit>.value(
          value: cubit,
          child: const MaterialApp(
            localizationsDelegates: [AppLocalizations.delegate],
            home: Scaffold(body: ManagerCopilotEntryCard(workspaceId: 'w-1')),
          ),
        ),
      );
      await tester.tap(find.byKey(const Key('manager-copilot-entry-card')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('copilot-input')), findsOneWidget);
    },
  );
}

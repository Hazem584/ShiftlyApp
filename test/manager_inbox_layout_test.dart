import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/theme/app_theme.dart';
import 'package:shiftly/features/team_work/domain/team_work_models.dart';
import 'package:shiftly/features/team_work/domain/team_work_repository.dart';
import 'package:shiftly/features/team_work/presentation/widgets/team_work_body.dart';

class _InboxRepository implements TeamWorkRepository {
  @override
  Future<WorkPage<WorkTask>> tasks(String workspaceId) async => WorkPage([
    WorkTask.fromJson({
      'id': 'late',
      'name': 'Adel Emam',
      'kind': 'LATE',
      'minutesLate': 37,
      'createdAt': '2026-12-03T06:36:00Z',
    }),
  ], 1);

  @override
  Future<List<AssignedTeamTask>> assignedTasks(
    String workspaceId, {
    String? status,
  }) async => [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('inbox sections are separated on a narrow RTL screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repository = _InboxRepository();
    getIt.registerSingleton<TeamWorkRepository>(repository);
    addTearDown(() => getIt.unregister<TeamWorkRepository>());
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme(),
        locale: const Locale('ar'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        home: TeamWorkBody(
          workspaceId: 'workspace',
          timezone: 'Africa/Cairo',
          manager: true,
          initialTab: 'tasks',
          repository: repository,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final assigned = find.byKey(const Key('assigned-team-tasks-card'));
    final late = find.byKey(const ValueKey('manager-inbox-follow-up-late'));
    expect(
      tester.getTopLeft(late).dy - tester.getBottomLeft(assigned).dy,
      greaterThan(16),
    );
    final attendance = find.byKey(const ValueKey('manager-action-attendance'));
    final leave = find.byKey(const ValueKey('manager-action-leave'));
    expect(
      tester.getTopLeft(leave).dy,
      greaterThan(tester.getTopLeft(attendance).dy),
    );
    expect(find.text('توزيع مهمة'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

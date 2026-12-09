import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/features/workspaces/domain/entities/workspace_activity_log.dart';
import 'package:shiftly/features/workspaces/domain/repositories/workspace_activity_repository.dart';
import 'package:shiftly/features/workspaces/presentation/screens/workspace_activity_log_screen.dart';

typedef _ActivityPage = ({List<WorkspaceActivityLog> items, bool hasNext});

class _ActivityRepository implements WorkspaceActivityRepository {
  final pending = <String, Completer<_ActivityPage>>{};

  @override
  Future<_ActivityPage> list(
    String workspaceId, {
    String? category,
    int page = 1,
  }) =>
      pending.putIfAbsent(category ?? '', Completer<_ActivityPage>.new).future;
}

WorkspaceActivityLog _activity(String id, String summary) =>
    WorkspaceActivityLog(
      id: id,
      summary: summary,
      action: 'UPDATED',
      entityType: 'PAYROLL',
      createdAt: DateTime.utc(2026, 12, 3, 10),
    );

void main() {
  testWidgets('activity keeps the selected filter and separates its entries', (
    tester,
  ) async {
    final repository = _ActivityRepository();
    getIt.registerSingleton<WorkspaceActivityRepository>(repository);
    addTearDown(() => getIt.unregister<WorkspaceActivityRepository>());
    await tester.pumpWidget(
      const MaterialApp(
        home: WorkspaceActivityLogScreen(workspaceId: 'workspace'),
      ),
    );
    await tester.tap(find.widgetWithText(ChoiceChip, 'Payroll'));
    repository.pending['PAYROLL']!.complete((
      items: [
        _activity('one', 'First payroll entry'),
        _activity('two', 'Second payroll entry'),
      ],
      hasNext: false,
    ));
    await tester.pumpAndSettle();
    repository.pending['']!.complete((
      items: [_activity('old', 'Stale result')],
      hasNext: false,
    ));
    await tester.pumpAndSettle();

    final first = find.byKey(const ValueKey('workspace-activity-one'));
    final second = find.byKey(const ValueKey('workspace-activity-two'));
    expect(tester.getTopLeft(second).dy - tester.getBottomLeft(first).dy, 12);
    expect(find.text('Stale result'), findsNothing);
  });
}

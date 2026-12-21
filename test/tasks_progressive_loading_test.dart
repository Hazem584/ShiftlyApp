import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/features/tasks/application/tasks_cubit.dart';
import 'package:shiftly/features/tasks/data/memory_task_repository.dart';
import 'package:shiftly/features/tasks/domain/personal_task.dart';
import 'package:shiftly/features/tasks/domain/task_reminders.dart';

import 'support/report_fixtures.dart';

class _DelayedCount extends MemoryTaskRepository {
  final count = Completer<TaskPage>();
  @override
  Future<TaskPage> list({required bool completed, required int page}) =>
      completed ? count.future : super.list(completed: completed, page: page);
}

void main() {
  test('selected tasks are visible before completed count returns', () async {
    final repo = _DelayedCount();
    await repo.create(
      workspaceId: 'workspace',
      title: 'Ready',
      description: '',
      dueAt: DateTime.utc(2030),
    );
    final cubit = TasksCubit(repo, const NoTaskReminders());
    addTearDown(cubit.close);
    final pending = cubit.bindSession(reportScope);
    await Future<void>.delayed(Duration.zero);
    expect(cubit.state.items.single.title, 'Ready');
    expect(cubit.state.loading, isFalse);
    expect(cubit.state.totalsAvailable, isFalse);
    repo.count.complete(const TaskPage([], 0));
    await pending;
    expect(cubit.state.totalsAvailable, isTrue);
  });
}

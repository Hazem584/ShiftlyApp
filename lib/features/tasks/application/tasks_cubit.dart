import 'package:shiftly/core/session/feature_scope.dart';

import '../domain/personal_task.dart';
import '../domain/task_reminders.dart';
import 'tasks_cubit_helpers.dart';
import 'tasks_cubit_mutation.dart';
import 'tasks_page_loader.dart';
import 'tasks_session_cubit.dart';

export 'tasks_state.dart';

class TasksCubit extends TasksSessionCubit {
  TasksCubit(
    super.repository,
    super.reminders, {
    super.enableRemoteReminders,
    super.homeWidget,
    super.clock,
  });
  @override
  Future<void> refresh() => Future.wait([
    load(),
    if (reminders.runtimeType != NoTaskReminders) syncReminders(),
    if (widgetSync != null) widgetSync!.refresh(),
  ]);

  Future<void> load({bool? completed, int? page}) async {
    if (scope == null || isClosed) return;
    final g = generation, req = ++loadId;
    await loadTasksPageIntoState(
      repository: repository,
      getState: () => state,
      emitState: emit,
      isValidRequest: () => valid(g) && req == loadId,
      reloadPage: load,
      completed: completed,
      page: page,
    );
  }

  Future<bool> _mutate(
    Future<void> Function(FeatureSessionScope) action, {
    PersonalTask? changedTask,
  }) {
    final g = generation;
    return runTaskMutation(
      scope: scope,
      getState: () => state,
      emitState: emit,
      isValid: () => valid(g),
      action: action,
      changedTask: changedTask,
      clearSignature: () => lastReminderSignature = null,
      enqueueReminder: (fn) => reminderQueue = reminderQueue
          .then((_) => fn())
          .catchError((Object _) {
            if (valid(g)) emit(state.copy(reminderError: true));
          }),
      reminders: reminders,
      refresh: refresh,
      syncReminders: syncReminders,
    );
  }

  Future<bool> save({
    PersonalTask? task,
    required String title,
    required String description,
    required DateTime dueAt,
    int? durationMinutes,
    bool remindDayBefore = false,
    bool remindHourBefore = false,
    List<DateTime> additionalDueAts = const [],
  }) => _mutate(
    (s) => savePersonalTask(
      repository,
      s,
      task: task,
      title: title,
      description: description,
      dueAt: dueAt,
      durationMinutes: durationMinutes,
      remindDayBefore: remindDayBefore,
      remindHourBefore: remindHourBefore,
      additionalDueAts: additionalDueAts,
    ),
    changedTask: task,
  );
  Future<bool> toggle(PersonalTask t) => _mutate(
    (_) => repository.update(t, completed: !t.completed),
    changedTask: t,
  );
  Future<bool> remove(PersonalTask t) =>
      _mutate((_) => repository.remove(t), changedTask: t);
  Future<PersonalTask?> resolveTap(String ownerId, String taskId) {
    final g = generation;
    bool current() => valid(g);
    return resolveOwnerTaskTap(repository, scope, ownerId, taskId, current);
  }
}

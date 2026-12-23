import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/session/feature_scope.dart';

import '../domain/task_home_widget.dart';
import '../domain/task_reminders.dart';
import '../domain/task_repository.dart';
import 'task_widget_sync.dart';
import 'tasks_cubit_helpers.dart';
import 'tasks_state.dart';

abstract class TasksSessionCubit extends Cubit<TasksState> {
  TasksSessionCubit(
    this.repository,
    this.reminders, {
    this.enableRemoteReminders,
    TaskHomeWidget? homeWidget,
    DateTime Function()? clock,
  }) : _homeWidget = homeWidget,
       _clock = clock ?? DateTime.now,
       super(const TasksState()) {
    if (homeWidget != null) {
      widgetSync = TaskWidgetSync(repository, homeWidget);
      unawaited(widgetSync!.bind(null));
    }
  }
  TaskWidgetSync? widgetSync;
  final TaskHomeWidget? _homeWidget;
  bool get canAddHomeWidget => _homeWidget?.isSupported ?? false;
  Future<bool> requestHomeWidget() =>
      _homeWidget?.requestPin() ?? Future.value(false);
  final DateTime Function() _clock;
  final TaskRepository repository;
  final TaskReminders reminders;
  final Future<void> Function()? enableRemoteReminders;
  FeatureSessionScope? scope;
  int generation = 0, loadId = 0;
  Future<void> reminderQueue = Future.value();
  String? lastReminderSignature;
  bool valid(int g) => !isClosed && g == generation;

  Future<void> bindSession(
    FeatureSessionScope? value, {
    bool eager = true,
  }) async {
    if (scope == value) return;
    final oldUser = scope?.userId;
    scope = value;
    final g = ++generation;
    lastReminderSignature = null;
    loadId++;
    emit(const TasksState());
    await widgetSync?.bind(value?.userId);
    if (!valid(g)) return;
    reminderQueue = reminderQueue
        .then((_) async {
          if (valid(g) && (oldUser != value?.userId || value == null)) {
            await reminders.clear();
          }
        })
        .catchError((Object _) {});
    await (value != null && eager ? refresh() : reminderQueue);
  }

  Future<void> refresh();
  Future<void> syncReminders({bool request = false}) {
    final g = generation;
    return reminderQueue = reminderQueue.then(
      (_) => !valid(g) || scope == null
          ? null
          : syncTaskRemindersFlow(
              repository: repository,
              reminders: reminders,
              user: scope!.userId,
              request: request,
              clock: _clock,
              enableRemoteReminders: enableRemoteReminders,
              isValid: () => valid(g),
              getLastSignature: () => lastReminderSignature,
              setLastSignature: (s) => lastReminderSignature = s,
              onPermission: (p) =>
                  emit(state.copy(reminderPermission: p, reminderError: false)),
              onError: () => emit(state.copy(reminderError: true)),
            ),
    );
  }

  @override
  Future<void> close() async {
    generation++;
    await reminderQueue;
    await reminders.close();
    await widgetSync?.close();
    return super.close();
  }
}

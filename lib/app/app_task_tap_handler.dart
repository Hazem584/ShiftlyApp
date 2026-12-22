import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:shiftly/core/session/feature_scope.dart';
import 'package:shiftly/features/notifications/domain/entities/push_notice.dart';
import 'package:shiftly/features/tasks/application/tasks_cubit.dart';
import 'package:shiftly/features/tasks/data/native_task_home_widget.dart';
import 'package:shiftly/features/tasks/domain/task_reminders.dart';

void refreshResumedTaskReminders(TasksCubit cubit) {
  if (WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed &&
      cubit.scope != null &&
      (cubit.reminders.runtimeType != NoTaskReminders ||
          cubit.widgetSync != null)) {
    cubit.syncReminders();
    cubit.widgetSync?.refresh();
  }
}

Future<Map<String, Object?>?> readInitialWidgetTaskTap() async {
  try {
    return await NativeTaskHomeWidget.channel.invokeMapMethod<String, Object?>(
      'initialTap',
    );
  } catch (_) {
    return null;
  }
}

Future<void> handlePendingAppTaskTap({
  required Map<String, Object?> tap,
  required FeatureSessionScope scope,
  required TasksCubit cubit,
  required GoRouter router,
  required bool Function() isMounted,
  required Future<void> Function(PushNotice) onPushOpened,
}) async {
  if (tap['kind'] == 'foreground-push') {
    final notice = PushNotice.fromData(tap);
    if (notice != null && isMounted()) await onPushOpened(notice);
    return;
  }
  final owner = tap['ownerId'], id = tap['taskId'];
  if (owner is! String || id is! String) return;
  if (id.isEmpty) {
    if ((owner.isEmpty || owner == scope.userId) && isMounted()) {
      router.push('/tasks');
    }
    return;
  }
  final task = await cubit.resolveTap(owner, id);
  if (task == null || !isMounted() || cubit.scope != scope) return;
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (isMounted() && cubit.scope == scope) {
      router.push(
        Uri(path: '/tasks', queryParameters: {'taskId': task.id}).toString(),
      );
    }
  });
  WidgetsBinding.instance.scheduleFrame();
}

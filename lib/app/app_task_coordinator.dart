import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:shiftly/app/app_task_tap_handler.dart';
import 'package:shiftly/core/session/feature_scope.dart';
import 'package:shiftly/features/notifications/domain/entities/push_notice.dart';
import 'package:shiftly/features/tasks/application/tasks_cubit.dart';
import 'package:shiftly/features/tasks/data/device_task_reminders.dart';
import 'package:shiftly/features/tasks/data/native_task_home_widget.dart';

class AppTaskCoordinator with WidgetsBindingObserver {
  AppTaskCoordinator(
    this.cubit,
    this.router,
    this.isMounted,
    this.onPushOpened,
  ) {
    WidgetsBinding.instance.addObserver(this);
    if (NativeTaskHomeWidget.supported) {
      NativeTaskHomeWidget.channel.setMethodCallHandler((call) async {
        if (call.method != 'opened' || call.arguments is! Map) return;
        _pending = Map<String, Object?>.from(call.arguments as Map);
        unawaited(openPending());
      });
      unawaited(
        readInitialWidgetTaskTap().then((tap) async {
          if (tap != null) {
            _pending = tap;
            await openPending();
          }
        }),
      );
    }
    final reminders = cubit.reminders;
    if (reminders is DeviceTaskReminders) {
      _taps = reminders.opened.stream.listen((tap) {
        _pending = tap;
        unawaited(openPending());
      });
    }
    _refresh = Timer.periodic(
      const Duration(minutes: 1),
      (_) => refreshResumedTaskReminders(cubit),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(openPending());
  }

  final TasksCubit cubit;
  final GoRouter router;
  final bool Function() isMounted;
  final Future<void> Function(PushNotice) onPushOpened;
  Timer? _refresh;
  StreamSubscription<Map<String, Object?>>? _taps;
  Map<String, Object?>? _pending;

  Future<void> bindSession(FeatureSessionScope? scope) async {
    final reminders = cubit.reminders;
    if (reminders is DeviceTaskReminders) {
      await reminders.bindNotificationOwner(scope?.userId);
    }
    await cubit.bindSession(scope, eager: false);
    await openPending();
  }

  Future<void> openPending() async {
    final reminders = cubit.reminders;
    if (reminders is DeviceTaskReminders && reminders.initialTap != null) {
      _pending ??= reminders.initialTap;
      reminders.initialTap = null;
    }
    final tap = _pending, scope = cubit.scope;
    if (tap == null || scope == null) return;
    _pending = null;
    await handlePendingAppTaskTap(
      tap: tap,
      scope: scope,
      cubit: cubit,
      router: router,
      isMounted: isMounted,
      onPushOpened: onPushOpened,
    );
  }

  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (NativeTaskHomeWidget.supported) {
      NativeTaskHomeWidget.channel.setMethodCallHandler(null);
    }
    _refresh?.cancel();
    unawaited(_taps?.cancel());
    unawaited(cubit.close());
  }
}

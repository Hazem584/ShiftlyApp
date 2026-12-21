import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/theme/collaboration_appearance.dart';

import '../application/tasks_cubit.dart';
import 'task_detail_screen.dart';
import 'tasks_screen.dart';
import 'widgets/tasks_screen_body.dart';

class TasksScreenState extends State<TasksScreen> {
  Timer? _refresh;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final cubit = context.read<TasksCubit>();
      if (!cubit.state.loading &&
          !cubit.state.totalsAvailable &&
          cubit.state.items.isEmpty) {
        unawaited(cubit.load());
      }
      unawaited(_openInitial());
    });
    _refresh = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted &&
          TickerMode.valuesOf(context).enabled &&
          WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
        final tasks = context.read<TasksCubit>();
        if (!tasks.state.loading && !tasks.state.saving) {
          unawaited(tasks.load());
        }
      }
    });
  }

  Future<void> _openInitial() async {
    if (widget.taskId == null) return;
    final cubit = context.read<TasksCubit>(), owner = cubit.scope?.userId;
    if (owner == null) return;
    final task = await cubit.resolveTap(owner, widget.taskId!);
    if (!mounted) return;
    if (task != null) {
      await showTaskDetails(context, task);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr('Task is no longer available.'))),
      );
    }
  }

  @override
  void dispose() {
    _refresh?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      CollaborationAppearance(child: Builder(builder: _body));

  Widget _body(BuildContext context) => BlocConsumer<TasksCubit, TasksState>(
    listenWhen: (b, a) => a.error != null && b.error != a.error,
    listener: (context, state) =>
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(context.tr(state.error!)))),
    builder: (context, state) => TasksScreenBody(state: state),
  );
}

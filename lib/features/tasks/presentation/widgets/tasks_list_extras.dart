import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/widgets/empty_state.dart';

import '../../application/tasks_cubit.dart';

Widget buildTasksEmptyState(BuildContext context, TasksState state) =>
    EmptyState(
      icon: Icons.task_alt_outlined,
      title: state.completed
          ? 'Completed tasks will appear here.'
          : 'A clear start.',
      message: state.completed
          ? 'A good day’s work. Open a completed task to reopen it.'
          : 'No open tasks yet. Add one for your next small win.',
    );

Widget buildTasksPager(
  BuildContext context,
  TasksState state,
  TasksCubit cubit,
) => Row(
  mainAxisAlignment: MainAxisAlignment.center,
  children: [
    IconButton(
      tooltip: context.tr('Previous page'),
      onPressed: state.page > 1 && !state.loading
          ? () => cubit.load(page: state.page - 1)
          : null,
      icon: const BackButtonIcon(),
    ),
    Text('${state.page}'),
    IconButton(
      tooltip: context.tr('Next page'),
      onPressed: state.page * 30 < state.total && !state.loading
          ? () => cubit.load(page: state.page + 1)
          : null,
      icon: const RotatedBox(quarterTurns: 2, child: BackButtonIcon()),
    ),
  ],
);

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/widgets/app_content_loading.dart';
import 'package:shiftly/core/widgets/dashboard_refresh.dart';

import '../../application/tasks_cubit.dart';
import '../task_actions.dart';
import '../task_detail_screen.dart';
import 'task_card.dart';
import 'task_progress_overview.dart';
import 'tasks_header_and_filters.dart';
import 'tasks_list_extras.dart';

class TasksListContent extends StatelessWidget {
  const TasksListContent({required this.state, super.key});
  final TasksState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<TasksCubit>();
    return DashboardRefresh(
      onRefresh: cubit.refresh,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!state.completed) ...[
                    TaskProgressOverview(
                      open: state.totalsAvailable ? state.openTotal : null,
                      done: state.totalsAvailable ? state.doneTotal : null,
                    ),
                    const SizedBox(height: 20),
                  ],
                  buildTasksFilterChips(context, state),
                  const SizedBox(height: 20),
                  if (state.loading && state.items.isEmpty)
                    const AppContentLoading(
                      compact: true,
                      label: 'Loading tasks',
                    ),
                  if (state.error != null) ...[
                    Text(
                      context.tr(state.error!),
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                    TextButton(
                      onPressed: cubit.refresh,
                      child: Text(context.tr('Try again')),
                    ),
                  ],
                  if (!state.loading &&
                      state.items.isEmpty &&
                      state.error == null)
                    buildTasksEmptyState(context, state),
                ],
              ),
            ),
          ),
          if (state.items.isNotEmpty)
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              sliver: SliverList.builder(
                itemCount: state.items.length,
                itemBuilder: (_, index) {
                  final task = state.items[index];
                  return Padding(
                    key: ValueKey(task.id),
                    padding: const EdgeInsets.only(bottom: 12),
                    child: TaskCard(
                      task: task,
                      busy: state.saving,
                      onOpen: () => showTaskDetails(context, task),
                      onToggle: () => togglePersonalTask(context, task),
                      onDelete: () => deletePersonalTask(context, task),
                    ),
                  );
                },
              ),
            ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
            sliver: SliverToBoxAdapter(
              child: (state.page > 1 || state.page * 30 < state.total)
                  ? buildTasksPager(context, state, cubit)
                  : const SizedBox.shrink(),
            ),
          ),
        ],
      ),
    );
  }
}

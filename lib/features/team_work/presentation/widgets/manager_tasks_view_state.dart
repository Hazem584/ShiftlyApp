import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/network/short_ttl_cache.dart';
import 'package:shiftly/features/manager_experience/presentation/manager_action_links.dart';
import 'package:shiftly/features/team_work/domain/team_work_models.dart';
import 'package:shiftly/features/team_work/presentation/cubit/work_feed_cubit.dart';
import 'package:shiftly/features/team_work/presentation/widgets/manager_task_card.dart';
import 'package:shiftly/features/team_work/presentation/widgets/manager_task_meta.dart';
import 'package:shiftly/features/team_work/presentation/widgets/manager_tasks_bulk_approve.dart';
import 'package:shiftly/features/team_work/presentation/widgets/manager_tasks_bulk_bar.dart';
import 'package:shiftly/features/team_work/presentation/widgets/manager_tasks_filter_bar.dart';
import 'package:shiftly/features/team_work/presentation/widgets/manager_tasks_review.dart';
import 'package:shiftly/features/team_work/presentation/widgets/manager_tasks_view.dart';
import 'package:shiftly/features/team_work/presentation/widgets/work_feed_view.dart';

class ManagerTasksViewState extends State<ManagerTasksView> {
  String _filter = 'ALL';
  bool _bulkBusy = false;
  bool _isCorr(WorkTask t) => t.kind == 'CORRECTION' || t.kind == 'ATTENDANCE';
  bool _isLate(WorkTask t) => t.kind == 'LATE' || t.kind == 'ABSENT';
  bool _matches(WorkTask task) => switch (_filter) {
    'URGENT' => task.kind == 'OPEN',
    'CORRECTION' => _isCorr(task),
    'LEAVE' => task.kind == 'LEAVE',
    'LATE' => _isLate(task),
    _ => true,
  };

  @override
  Widget build(BuildContext context) => WorkFeedView(
    cubit: widget.cubit,
    animateReviews: true,
    itemFilter: _matches,
    itemSorter: compareManagerTasks,
    header: BlocBuilder<WorkFeedCubit<WorkTask>, WorkFeedState<WorkTask>>(
      bloc: widget.cubit,
      builder: (context, state) {
        final items = state.items;
        final approvable = items.where((t) => t.kind == 'LEAVE').toList();
        final urgent = items.where((t) => t.kind == 'OPEN').length;
        final corr = items.where(_isCorr).length;
        final late = items.where(_isLate).length;
        return Column(
          spacing: 14,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ManagerActionLinks(
              leaveCount: approvable.length,
              correctionCount: corr,
            ),
            if (approvable.length >= 2)
              ManagerTasksBulkBar(
                count: approvable.length,
                busy: _bulkBusy,
                onApproveAll: () => approveAllManagerTasks(
                  context,
                  cubit: widget.cubit,
                  workspaceId: widget.workspaceId,
                  tasks: approvable,
                  setBusy: (b) => setState(() => _bulkBusy = b),
                  onReviewed: widget.onReviewed,
                ),
              ),
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: ManagerTasksFilterBar(
                totalCount: items.length,
                urgentCount: urgent,
                correctionCount: corr,
                leaveCount: approvable.length,
                lateCount: late,
                selected: _filter,
                onSelected: (v) => setState(() => _filter = v),
              ),
            ),
          ],
        );
      },
    ),
    itemBuilder: (context, task, busy) => ManagerTaskCard(
      key: ValueKey('manager-inbox-follow-up-${task.id}'),
      task: task,
      workspaceId: widget.workspaceId,
      timezone: widget.timezone,
      busy: busy || _bulkBusy,
      onDecision: (approve) => reviewManagerTask(
        context,
        cubit: widget.cubit,
        workspaceId: widget.workspaceId,
        task: task,
        approve: approve,
      ),
      onCorrectionReviewed: () async {
        ShortTtlCache.clearAll();
        await widget.cubit.load();
        widget.onReviewed();
      },
    ),
  );
}

import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/network/short_ttl_cache.dart';
import 'package:shiftly/core/widgets/confirm_action.dart';
import 'package:shiftly/features/team_work/domain/team_work_models.dart';
import 'package:shiftly/features/team_work/presentation/cubit/work_feed_cubit.dart';
import 'package:shiftly/features/team_work/presentation/widgets/manager_tasks_review.dart';

Future<void> approveAllManagerTasks(
  BuildContext context, {
  required WorkFeedCubit<WorkTask> cubit,
  required String workspaceId,
  required List<WorkTask> tasks,
  required ValueChanged<bool> setBusy,
  required VoidCallback onReviewed,
}) async {
  if (tasks.isEmpty) return;
  final ok = await confirmAction(
    context,
    title: 'Approve all pending items?',
    message: '${tasks.length} ${context.tr('Pending')}',
    action: 'Approve all',
    actionKey: 'confirm-approve-all',
  );
  if (!ok || !context.mounted) return;
  setBusy(true);
  for (final task in tasks) {
    if (!context.mounted) break;
    await reviewManagerTask(
      context,
      cubit: cubit,
      workspaceId: workspaceId,
      task: task,
      approve: true,
    );
  }
  ShortTtlCache.clearAll();
  if (context.mounted) {
    setBusy(false);
    onReviewed();
  }
}

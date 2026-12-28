import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/utils/workspace_time.dart';
import 'package:shiftly/core/widgets/motion_helpers.dart';
import 'package:shiftly/core/widgets/surface_card.dart';
import 'package:shiftly/features/team_work/domain/team_work_models.dart';
import 'package:shiftly/features/team_work/presentation/widgets/manager_task_actions.dart';
import 'package:shiftly/features/team_work/presentation/widgets/manager_task_card_header.dart';

class ManagerTaskCard extends StatelessWidget {
  const ManagerTaskCard({
    super.key,
    required this.task,
    required this.workspaceId,
    required this.timezone,
    required this.busy,
    required this.onDecision,
    required this.onCorrectionReviewed,
  });

  final WorkTask task;
  final String workspaceId, timezone;
  final bool busy;
  final ValueChanged<bool> onDecision;
  final Future<void> Function() onCorrectionReviewed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toString();
    String fmt(DateTime d) =>
        WorkspaceTime.dateTime(d, timezone, locale: locale);
    return AnimatedOpacity(
      opacity: busy ? 0.65 : 1.0,
      duration: motionDuration(context, 180),
      child: AnimatedScale(
        scale: busy ? 0.98 : 1.0,
        duration: motionDuration(context, 180),
        curve: Curves.easeOutCubic,
        child: AnimatedSize(
          duration: motionDuration(context, 220),
          curve: Curves.easeOutCubic,
          child: SurfaceCard(
            child: Column(
              spacing: 8,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ManagerTaskCardHeader(task: task),
                Text(fmt(task.createdAt), style: theme.textTheme.bodySmall),
                if (task.startsAt case final start?)
                  Text(
                    [
                      fmt(start),
                      if (task.endsAt case final end?) fmt(end),
                    ].join(' – '),
                  ),
                if (task.detail?.isNotEmpty == true) Text(task.detail!),
                if (task.minutesLate case final minutes?)
                  Text(
                    context.tr('Late by {minutes} minutes', {
                      'minutes': '$minutes',
                    }),
                  ),
                buildManagerTaskActions(
                  context,
                  task: task,
                  workspaceId: workspaceId,
                  timezone: timezone,
                  busy: busy,
                  onDecision: onDecision,
                  onCorrectionReviewed: onCorrectionReviewed,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/utils/workspace_time.dart';
import 'package:shiftly/core/widgets/surface_card.dart';
import 'package:shiftly/features/team_work/domain/team_work_models.dart';
import 'package:shiftly/features/team_work/presentation/widgets/manager_task_actions.dart';

import 'manager_task_meta.dart';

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
    final (label, icon) = managerTaskMeta(task.kind);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final locale = Localizations.localeOf(context).toString();
    String format(DateTime d) =>
        WorkspaceTime.dateTime(d, timezone, locale: locale);
    return SurfaceCard(
      child: Column(
        spacing: 8,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MergeSemantics(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: colors.tertiaryContainer,
                  foregroundColor: colors.onTertiaryContainer,
                  child: Icon(icon, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.tr(label),
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: colors.primary,
                        ),
                      ),
                      Text(task.name, style: theme.textTheme.titleMedium),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Text(format(task.createdAt), style: theme.textTheme.bodySmall),
          if (task.startsAt case final start?)
            Text(
              [
                format(start),
                if (task.endsAt case final end?) format(end),
              ].join(' – '),
            ),
          if (task.detail?.isNotEmpty == true) Text(task.detail!),
          if (task.minutesLate case final minutes?)
            Text(
              context.tr('Late by {minutes} minutes', {'minutes': '$minutes'}),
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
    );
  }
}

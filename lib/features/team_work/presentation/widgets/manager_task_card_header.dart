import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/team_work/domain/team_work_models.dart';
import 'package:shiftly/features/team_work/presentation/widgets/manager_task_meta.dart';

class ManagerTaskCardHeader extends StatelessWidget {
  const ManagerTaskCardHeader({required this.task, super.key});

  final WorkTask task;

  Widget _pill(BuildContext context, String text, Color tone) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
    decoration: BoxDecoration(
      color: tone.withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      context.tr(text),
      style: Theme.of(context).textTheme.labelSmall
          ?.copyWith(color: tone, fontWeight: FontWeight.w700),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (label, icon) = managerTaskMeta(task.kind);
    final tone = managerTaskTone(task.kind, theme.colorScheme);
    final (pLabel, pTone) = managerTaskPriorityBadge(
      task.kind,
      theme.colorScheme,
    );
    return MergeSemantics(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: tone.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 20, color: tone),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    _pill(context, label, tone),
                    _pill(context, pLabel, pTone),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  task.name,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/utils/app_haptics.dart';
import 'package:shiftly/core/widgets/animated_press_scale.dart';
import 'package:shiftly/features/team_work/domain/team_work_models.dart';

class ManagerReviewSummaryTile extends StatelessWidget {
  const ManagerReviewSummaryTile({required this.tasks, super.key});

  final List<WorkTask>? tasks;

  @override
  Widget build(BuildContext context) {
    int count(String kind) => tasks!.where((t) => t.kind == kind).length;
    final colors = Theme.of(context).colorScheme;
    return AnimatedPressScale(
      child: Card(
        child: ListTile(
          key: const Key('manager-action-inbox'),
          contentPadding: const EdgeInsets.all(16),
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: colors.primaryContainer.withValues(alpha: 0.65),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.assignment_outlined,
              size: 20,
              color: colors.primary,
            ),
          ),
          title: Text(context.tr('Attendance & requests')),
          subtitle: Text(
            tasks == null
                ? context.tr('Attendance, leave and correction decisions')
                : context.tr(
                    '{attendance} attendance · {leave} leave · {correction} correction',
                    {
                      'attendance': '${count('ATTENDANCE')}',
                      'leave': '${count('LEAVE')}',
                      'correction': '${count('CORRECTION')}',
                    },
                  ),
          ),
          trailing: const ExcludeSemantics(
            child: Icon(Icons.chevron_right_rounded),
          ),
          onTap: () {
            hapticSelection();
            context.push('/work?tab=tasks');
          },
        ),
      ),
    );
  }
}

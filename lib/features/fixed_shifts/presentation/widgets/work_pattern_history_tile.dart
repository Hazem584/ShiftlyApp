import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/utils/workspace_time.dart';
import 'package:shiftly/features/fixed_shifts/domain/entities/work_pattern.dart';
import 'package:shiftly/features/fixed_shifts/presentation/utils/saved_schedule_formatter.dart';
import 'package:shiftly/features/fixed_shifts/presentation/widgets/weekday_row.dart';

class WorkPatternHistoryTile extends StatelessWidget {
  const WorkPatternHistoryTile({
    required this.pattern,
    required this.isCurrent,
    required this.timezone,
    super.key,
  });
  final WorkPattern pattern;
  final bool isCurrent;
  final String timezone;

  @override
  Widget build(BuildContext context) {
    final isFuture =
        !isCurrent &&
        pattern.effectiveFrom.compareTo(
              WorkspaceTime.dateKey(DateTime.now().toUtc(), timezone),
            ) >
            0;
    final statusLabel = isCurrent
        ? context.tr('Current')
        : isFuture
        ? context.tr('Upcoming')
        : context.tr('Previous');
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isCurrent
                    ? Icons.check_circle_outline
                    : Icons.history_rounded,
                size: 18,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  pattern.assignmentSnapshot != null
                      ? savedScheduleLabel(context, pattern.assignmentSnapshot!)
                      : statusLabel,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          WeekdayRow(days: pattern.expectedWeekdays),
          const SizedBox(height: 4),
          Text(
            '$statusLabel · ${pattern.effectiveFrom} → ${pattern.effectiveTo ?? context.tr('ongoing')}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

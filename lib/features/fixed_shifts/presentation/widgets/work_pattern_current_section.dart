import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/theme/app_palette.dart';
import 'package:shiftly/core/widgets/app_content_loading.dart';
import 'package:shiftly/features/fixed_shifts/presentation/cubit/fixed_shifts_cubit.dart';
import 'package:shiftly/features/fixed_shifts/presentation/utils/saved_schedule_formatter.dart';
import 'package:shiftly/features/fixed_shifts/presentation/widgets/weekday_row.dart';

import 'work_pattern_heading.dart';

export 'work_pattern_footer_section.dart';

List<Widget> buildWorkPatternCurrentSection(
  BuildContext context,
  WorkPatternState state,
) {
  final scheme = Theme.of(context).colorScheme;
  return [
    workPatternHeading(context),
    if (state.loading) const AppContentLoading(rows: 1),
    const SizedBox(height: 14),
    if (state.failure != null) ...[
      Text(
        context.tr(state.failure!.message),
        style: TextStyle(color: AppPalette.of(context).error),
      ),
      const SizedBox(height: 10),
    ],
    if (state.history?.current case final current?)
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: scheme.outlineVariant),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              current.assignmentSnapshot != null
                  ? savedScheduleLabel(context, current.assignmentSnapshot!)
                  : context.tr('Assigned shift'),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 10),
            WeekdayRow(days: current.expectedWeekdays),
            const SizedBox(height: 10),
            Text(
              context.tr('Starts {value1}{value2}', {
                'value1': current.effectiveFrom,
                'value2': current.effectiveTo == null
                    ? ''
                    : context.tr(' → {date}', {
                        'date': '${current.effectiveTo}',
                      }),
              }),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      )
    else
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: scheme.outlineVariant),
        ),
        child: Text(
          context.tr('No shift assigned yet. Schedule a shift below.'),
        ),
      ),
  ];
}

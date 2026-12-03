import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/theme/app_palette.dart';
import 'package:shiftly/core/utils/workspace_time.dart';
import 'package:shiftly/core/widgets/app_content_loading.dart';
import 'package:shiftly/features/fixed_shifts/presentation/cubit/fixed_shifts_cubit.dart';
import 'package:shiftly/features/fixed_shifts/presentation/utils/saved_schedule_formatter.dart';
import 'package:shiftly/features/fixed_shifts/presentation/widgets/weekday_row.dart';

List<Widget> buildWorkPatternCurrentSection(
  BuildContext context,
  WorkPatternState state,
) {
  final scheme = Theme.of(context).colorScheme;
  return [
    Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: scheme.primaryContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            Icons.event_repeat_rounded,
            color: scheme.primary,
            size: 22,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.tr('Current schedule'),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Text(
                context.tr('Regular working days and assigned shift'),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: context.tr('Refresh work pattern'),
          onPressed: () => context.read<WorkPatternCubit>().load(retain: true),
          icon: const Icon(Icons.refresh_rounded),
        ),
      ],
    ),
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

List<Widget> buildWorkPatternFooterSection({
  required BuildContext context,
  required WorkPatternState state,
  required String timezone,
  required bool canEdit,
  required VoidCallback onReplace,
}) => [
  const SizedBox(height: 16),
  SizedBox(
    width: double.infinity,
    child: FilledButton.icon(
      key: const Key('replace-work-pattern'),
      onPressed:
          !canEdit ||
              state.saving ||
              state.loading ||
              !WorkspaceTime.isValid(timezone)
          ? null
          : onReplace,
      icon: state.saving
          ? const SizedBox.square(
              dimension: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.edit_calendar_outlined),
      label: Text(
        canEdit
            ? context.tr('Schedule new shift')
            : context.tr('Employee is inactive'),
      ),
    ),
  ),
];

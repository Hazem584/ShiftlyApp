import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/utils/workspace_time.dart';
import 'package:shiftly/features/fixed_shifts/presentation/cubit/fixed_shifts_cubit.dart';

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

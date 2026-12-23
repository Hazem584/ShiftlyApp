import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/theme/manager_design.dart';
import 'package:shiftly/features/fixed_shifts/presentation/cubit/fixed_shifts_cubit.dart';

List<Widget> buildTemplateEditorActions({
  required BuildContext context,
  required ManagerTemplatesState state,
  required int step,
  required VoidCallback onContinue,
  required VoidCallback onSave,
}) {
  final isStep0 = ManagerDesign.applies(context) && step == 0;
  return [
    OutlinedButton(
      onPressed: state.saving ? null : () => Navigator.pop(context),
      child: Text(context.tr('Cancel')),
    ),
    FilledButton(
      key: const Key('save-shift-template'),
      onPressed: state.saving ? null : (isStep0 ? onContinue : onSave),
      child: state.saving
          ? const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Text(context.tr(isStep0 ? 'Continue to policy' : 'Save template')),
    ),
  ];
}

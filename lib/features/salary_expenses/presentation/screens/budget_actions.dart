import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import '../budget_preferences.dart';
import '../cubit/salary_expenses_cubit.dart';
import '../widgets/budget_copy.dart';
import '../widgets/budget_settings.dart';

List<Widget> budgetActions(
  BuildContext context,
  SalaryExpensesCubit c,
  BudgetPreferences? settings,
) {
  final s = c.state, disabled = s.busy || !s.ready;
  return [
    IconButton(
      tooltip: context.tr('Hide amounts'),
      onPressed: disabled ? null : c.hide,
      icon: Icon(s.hidden ? Icons.visibility_off : Icons.visibility),
    ),
    IconButton(
      tooltip: context.tr('Copy previous month'),
      onPressed: disabled ? null : () => previewCopy(context, c),
      icon: const Icon(Icons.copy_all_outlined),
    ),
    if (settings != null)
      IconButton(
        tooltip: context.tr('Settings'),
        onPressed: disabled ? null : () => budgetSettings(context, settings, c),
        icon: const Icon(Icons.settings_outlined),
      ),
  ];
}

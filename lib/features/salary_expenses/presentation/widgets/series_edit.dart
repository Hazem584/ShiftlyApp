import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import 'budget_draft.dart';

Widget seriesEdit(BuildContext context, BudgetDraft d, VoidCallback update) {
  if (d.initial?.seriesId == null) return const SizedBox.shrink();
  return SwitchListTile(
    contentPadding: EdgeInsets.zero,
    title: Text(context.tr('Also edit future unpaid payments')),
    value: d.following,
    onChanged: (v) {
      d.following = v;
      update();
    },
  );
}

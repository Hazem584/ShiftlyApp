import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import '../../domain/team_directory.dart';
import 'team_directory_state.dart';

Widget directorySort(BuildContext ctx, TeamDirectoryState state) {
  Widget pick(
    String label,
    List<String> values,
    String value,
    ValueChanged<String> change,
  ) => Expanded(
    child: DropdownButtonFormField<String>(
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(labelText: ctx.tr(label)),
      items: [
        for (final v in values)
          DropdownMenuItem(value: v, child: Text(ctx.tr(v))),
      ],
      onChanged: (v) => state.change(() => change(v!)),
    ),
  );
  return Padding(
    padding: const EdgeInsets.all(12),
    child: Row(
      spacing: 10,
      children: [
        pick('Sort by', orders, state.order, (v) => state.order = v),
        pick('Filter', filters, state.filter, (v) {
          state.filter = v;
          state.selected.clear();
        }),
      ],
    ),
  );
}

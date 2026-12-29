import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/models/employee.dart';
import 'package:shiftly/features/team_work/presentation/dialogs/assign_team_task_dialog.dart';

import '../widgets/employee_attendance_pill.dart';
import '../widgets/live_shift.dart';
import 'directory_sort.dart';
import 'team_compare.dart';
import 'team_directory_state.dart';

Widget directoryView(
  BuildContext ctx,
  TeamDirectoryState state,
  List<Employee> people,
) {
  final chosen = people.where((e) => state.selected.contains(e.id)).toList();
  final ws = state.widget.scope.workspaceId;
  return Column(
    children: [
      directorySort(ctx, state),
      Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text('${chosen.length} / ${people.length}'),
          IconButton(
            tooltip: ctx.tr('Assign task'),
            onPressed:
                chosen.isEmpty ||
                    chosen.any(
                      (e) => e.employmentStatus != EmploymentStatus.active,
                    )
                ? null
                : () => showAssignTeamTaskDialog(
                    ctx,
                    workspaceId: ws,
                    initial: chosen,
                  ),
            icon: const Icon(Icons.assignment_add),
          ),
          IconButton(
            tooltip: ctx.tr('Compare attendance'),
            onPressed: chosen.length < 2
                ? null
                : () => compareTeam(ctx, ws, chosen),
            icon: const Icon(Icons.compare_arrows),
          ),
          IconButton(
            tooltip: ctx.tr(
              chosen.isEmpty ? 'Export filtered CSV' : 'Export selected CSV',
            ),
            onPressed: people.isEmpty
                ? null
                : () => state.api
                      .exportPeople(chosen.isEmpty ? people : chosen)
                      .catchError((Object _) => state.toast("Export failed")),
            icon: const Icon(Icons.download),
          ),
        ],
      ),
      if (people.isEmpty) Text(ctx.tr('No matching employees')),
      Expanded(
        child: ListView.builder(
          itemCount: people.length,
          itemBuilder: (_, i) {
            final e = people[i], checked = state.selected.contains(e.id);
            return CheckboxListTile(
              key: ValueKey(e.id),
              value: checked,
              title: Text(e.displayName),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  EmployeeAttendancePill(employee: e),
                  LiveShift(e),
                ],
              ),
              onChanged: !checked && chosen.length >= 50
                  ? null
                  : (v) => state.change(() {
                      if (v!) {
                        state.selected.add(e.id);
                      } else {
                        state.selected.remove(e.id);
                      }
                    }),
            );
          },
        ),
      ),
    ],
  );
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import 'team_cubit.dart';
import 'team_state.dart';

List<Widget> teamFilters(
  BuildContext context,
  TeamState state, {
  bool footer = false,
}) {
  final team = state.team!, cubit = context.read<TeamCubit>();
  if (footer) {
    return [
      if (team.more || team.page > 1)
        SafeArea(
          top: false,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                onPressed: team.page == 1
                    ? null
                    : () => cubit.load(page: team.page - 1, unit: state.unit),
                icon: const Icon(Icons.chevron_left),
              ),
              Text("${team.page} · ${context.tr('Current page')}"),
              IconButton(
                onPressed: !team.more
                    ? null
                    : () => cubit.load(page: team.page + 1, unit: state.unit),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
        ),
    ];
  }
  return [
    if (team.units.isNotEmpty)
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: DropdownButton<String>(
          isExpanded: true,
          value: team.units.any((u) => u['id'] == state.unit) ? state.unit : '',
          items: [
            DropdownMenuItem(
              value: '',
              child: Text(context.tr('All my teams')),
            ),
            for (final u in team.units)
              DropdownMenuItem(
                value: u['id'],
                child: Text(u['name'], overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: (id) => cubit.load(unit: id == '' ? null : id),
        ),
      ),
  ];
}

Widget teamLoading(BuildContext context, bool failed) {
  final cubit = context.read<TeamCubit>();
  return Center(
    child: failed
        ? FilledButton.icon(
            onPressed: cubit.refresh,
            icon: const Icon(Icons.refresh),
            label: Text(context.tr('Retry')),
          )
        : const CircularProgressIndicator(),
  );
}

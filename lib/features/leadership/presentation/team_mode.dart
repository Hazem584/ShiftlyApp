import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import 'team_cubit.dart';
import 'team_state.dart';

Widget teamMode(BuildContext context, bool manager, TeamState state) {
  final cubit = context.read<TeamCubit>();
  return SafeArea(
    bottom: false,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: SegmentedButton<bool>(
        showSelectedIcon: false,
        segments: [
          ButtonSegment(
            value: false,
            label: Text(context.tr(manager ? 'Workspace' : 'Personal')),
            icon: const Icon(Icons.person_outline),
          ),
          ButtonSegment(
            value: true,
            label: Text(context.tr('Manage')),
            icon: const Icon(Icons.groups_outlined),
          ),
        ],
        selected: {state.manage},
        onSelectionChanged: state.busy
            ? null
            : (v) {
                if (v.first == state.manage) return;
                if (v.first) {
                  cubit.load();
                } else {
                  cubit.personal();
                }
              },
      ),
    ),
  );
}

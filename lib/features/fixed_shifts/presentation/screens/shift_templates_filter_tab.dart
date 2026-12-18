import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import '../cubit/fixed_shifts_cubit.dart';
import 'shift_templates_body.dart';

Widget buildShiftsTab(BuildContext context, ManagerTemplatesState state) =>
    Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ChoiceChip(
                label: Text(context.tr('Active')),
                selected: !state.includeArchived,
                onSelected: (_) => context.read<ManagerTemplatesCubit>().load(
                  includeArchived: false,
                ),
              ),
              ChoiceChip(
                key: const Key('show-archived-templates'),
                label: Text(context.tr('Archived')),
                selected: state.includeArchived,
                onSelected: (v) => context.read<ManagerTemplatesCubit>().load(
                  includeArchived: v,
                ),
              ),
            ],
          ),
        ),
        Expanded(child: buildShiftTemplatesBody(context, state)),
      ],
    );

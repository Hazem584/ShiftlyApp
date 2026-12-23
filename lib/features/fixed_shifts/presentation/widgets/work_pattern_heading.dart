import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/fixed_shifts/presentation/cubit/fixed_shifts_cubit.dart';

Widget workPatternHeading(BuildContext context) {
  final scheme = Theme.of(context).colorScheme;
  return Row(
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
  );
}

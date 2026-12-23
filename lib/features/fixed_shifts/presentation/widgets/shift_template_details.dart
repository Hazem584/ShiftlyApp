import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/fixed_shifts/domain/repositories/fixed_shift_repository.dart';

Widget shiftTemplateDetails(BuildContext context, ShiftTemplate template) =>
    Wrap(
      spacing: 8,
      runSpacing: 6,
      children: [
        if (template.workLocationName != null)
          _pill(context, Icons.place_outlined, template.workLocationName!),
        _pill(
          context,
          Icons.timer_outlined,
          '${context.tr('Grace minutes')}: ${template.graceMinutes}',
        ),
        if (template.breakMinutes > 0)
          _pill(
            context,
            Icons.free_breakfast_outlined,
            '${context.tr('Break minutes')}: ${template.breakMinutes}',
          ),
      ],
    );
Widget _pill(BuildContext context, IconData icon, String label) => Container(
  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
  decoration: BoxDecoration(
    color: Theme.of(context).colorScheme.surfaceContainerLow,
    borderRadius: BorderRadius.circular(999),
  ),
  child: Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 14),
      const SizedBox(width: 4),
      Flexible(
        child: Text(
          label,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ),
    ],
  ),
);

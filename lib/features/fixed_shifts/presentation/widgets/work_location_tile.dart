import 'package:flutter/material.dart';
import 'package:shiftly/core/theme/app_palette.dart';
import 'package:shiftly/features/fixed_shifts/domain/repositories/work_location_repository.dart';

Widget workLocationTile(
  BuildContext context,
  WorkspaceWorkLocation loc,
  bool disabled,
  ValueChanged<WorkspaceWorkLocation> onEdit,
  ValueChanged<WorkspaceWorkLocation> onArchive,
) {
  final scheme = Theme.of(context).colorScheme;
  final theme = Theme.of(context);
  final palette = AppPalette.of(context);
  return Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    decoration: BoxDecoration(
      color: palette.field,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: palette.borderColor),
    ),
    child: Row(
      children: [
        Icon(Icons.place_outlined, size: 20, color: scheme.primary),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                loc.name,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${loc.radiusMeters}m · ${loc.latitude.toStringAsFixed(4)}, ${loc.longitude.toStringAsFixed(4)}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: palette.textSecondary,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          icon: const Icon(Icons.edit_outlined, size: 19),
          onPressed: disabled ? null : () => onEdit(loc),
        ),
        IconButton(
          icon: const Icon(Icons.delete_outline, size: 19),
          onPressed: disabled ? null : () => onArchive(loc),
        ),
      ],
    ),
  );
}

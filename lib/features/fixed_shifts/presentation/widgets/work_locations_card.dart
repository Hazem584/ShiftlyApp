import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/theme/app_palette.dart';
import 'package:shiftly/core/widgets/app_content_loading.dart';
import 'package:shiftly/core/widgets/surface_card.dart';
import 'package:shiftly/features/fixed_shifts/domain/repositories/work_location_repository.dart';

Widget buildWorkLocationsCard({
  required BuildContext context,
  required String mode,
  required String selfieMode,
  required List<WorkspaceWorkLocation> locations,
  required bool loading,
  required bool busy,
  required String? error,
  required ValueChanged<String> onModeChanged,
  required ValueChanged<String> onSelfieModeChanged,
  required VoidCallback onAdd,
  required ValueChanged<WorkspaceWorkLocation> onEdit,
  required ValueChanged<WorkspaceWorkLocation> onArchive,
  required VoidCallback onRefresh,
}) {
  final disabled = loading || busy;
  final scheme = Theme.of(context).colorScheme;
  final theme = Theme.of(context);
  final palette = AppPalette.of(context);
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SurfaceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  Icons.verified_user_outlined,
                  size: 20,
                  color: scheme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    context.tr('Attendance rules'),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: context.tr('Refresh'),
                  onPressed: disabled ? null : onRefresh,
                  icon: const Icon(Icons.refresh_rounded, size: 20),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              context.tr('Workplace location check'),
              style: theme.textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            _segmentedRow(
              context,
              'geofence-mode',
              mode,
              const [
                ('OFF', 'Off'),
                ('WARN', 'Warn'),
                ('ENFORCE', 'Enforce'),
              ],
              disabled,
              onModeChanged,
            ),
            const SizedBox(height: 16),
            Text(
              context.tr('Front-camera selfie at clock-in'),
              style: theme.textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            _segmentedRow(
              context,
              'selfie-mode',
              selfieMode,
              const [
                ('OFF', 'Off'),
                ('OPTIONAL', 'Optional'),
                ('REQUIRED', 'Required'),
              ],
              disabled,
              onSelfieModeChanged,
            ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      SurfaceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.place_outlined, size: 20, color: scheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    context.tr('Work locations'),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                FilledButton.tonalIcon(
                  key: const Key('add-work-location'),
                  onPressed: disabled ? null : onAdd,
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: Text(context.tr('Add')),
                ),
              ],
            ),
            if (error != null) ...[
              const SizedBox(height: 10),
              Text(
                context.tr(error),
                style: TextStyle(color: scheme.error),
              ),
            ],
            const SizedBox(height: 12),
            if (loading) const AppContentLoading(rows: 1),
            if (!loading && locations.isEmpty)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: palette.field,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  context.tr('No work locations added yet.'),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: palette.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            for (final loc in locations) ...[
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: palette.field,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: palette.borderColor),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.place_outlined,
                      size: 20,
                      color: scheme.primary,
                    ),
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
              ),
            ],
          ],
        ),
      ),
    ],
  );
}

Widget _segmentedRow(
  BuildContext context,
  String keyPrefix,
  String selected,
  List<(String, String)> options,
  bool disabled,
  ValueChanged<String> onSelect,
) {
  final palette = AppPalette.of(context);
  final theme = Theme.of(context);
  return Container(
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(
      color: palette.field,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: palette.borderColor),
    ),
    child: Row(
      children: [
        for (final item in options)
          Expanded(
            child: MouseRegion(
              cursor: disabled
                  ? SystemMouseCursors.basic
                  : SystemMouseCursors.click,
              child: GestureDetector(
                key: Key('$keyPrefix-${item.$1}'),
                behavior: HitTestBehavior.opaque,
                onTap: disabled ? null : () => onSelect(item.$1),
                child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 6),
                decoration: BoxDecoration(
                  color: selected == item.$1
                      ? palette.surface
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Text(
                  context.tr(item.$2),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: selected == item.$1
                        ? FontWeight.w700
                        : FontWeight.w500,
                    color: selected == item.$1
                        ? theme.colorScheme.primary
                        : palette.textSecondary,
                  ),
                ),
              ),
            ),
            ),
          ),
      ],
    ),
  );
}

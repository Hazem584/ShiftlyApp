import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/theme/app_palette.dart';
import 'package:shiftly/core/widgets/app_content_loading.dart';
import 'package:shiftly/core/widgets/surface_card.dart';
import 'package:shiftly/features/fixed_shifts/domain/repositories/work_location_repository.dart';

import 'work_location_rules.dart';
import 'work_location_tile.dart';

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
  bool deviceBindingEnabled = false,
  bool selfieLivenessRequired = false,
  ValueChanged<bool>? onDeviceBindingChanged,
  ValueChanged<bool>? onLivenessChanged,
}) {
  final disabled = loading || busy;
  final scheme = Theme.of(context).colorScheme;
  final theme = Theme.of(context);
  final palette = AppPalette.of(context);
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      workLocationRules(
        context,
        mode,
        selfieMode,
        disabled,
        onModeChanged,
        onSelfieModeChanged,
        onRefresh,
        deviceBindingEnabled: deviceBindingEnabled,
        selfieLivenessRequired: selfieLivenessRequired,
        onDeviceBindingChanged: onDeviceBindingChanged,
        onLivenessChanged: onLivenessChanged,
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
              Text(context.tr(error), style: TextStyle(color: scheme.error)),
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
            for (final loc in locations)
              workLocationTile(context, loc, disabled, onEdit, onArchive),
          ],
        ),
      ),
    ],
  );
}

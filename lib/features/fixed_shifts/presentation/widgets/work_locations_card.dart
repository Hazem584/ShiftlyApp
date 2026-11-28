import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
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
  return SurfaceCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(Icons.verified_user_outlined, color: scheme.primary),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                context.tr('Workplace locations & Geofence'),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            IconButton(
              onPressed: disabled ? null : onRefresh,
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          context.tr(
            'Verify that employees clock in from an approved branch radius.',
          ),
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 12),
        Text(
          context.tr('Workplace location check'),
          style: Theme.of(context).textTheme.labelLarge,
        ),
        const SizedBox(height: 6),
        _chipsRow(
          context,
          'geofence-mode',
          mode,
          const [
            ('OFF', 'Off'),
            ('WARN', 'Warn only'),
            ('ENFORCE', 'Enforce on clock-in'),
          ],
          disabled,
          onModeChanged,
        ),
        const SizedBox(height: 12),
        Text(
          context.tr('Front-camera selfie at clock-in'),
          style: Theme.of(context).textTheme.labelLarge,
        ),
        const SizedBox(height: 6),
        _chipsRow(
          context,
          'selfie-mode',
          selfieMode,
          const [
            ('OFF', 'Off'),
            ('OPTIONAL', 'Optional selfie'),
            ('REQUIRED', 'Required selfie'),
          ],
          disabled,
          onSelfieModeChanged,
        ),
        const Divider(height: 24),
        Row(
          children: [
            Expanded(
              child: Text(
                context.tr('Work location'),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            FilledButton.tonalIcon(
              key: const Key('add-work-location'),
              onPressed: disabled ? null : onAdd,
              icon: const Icon(Icons.add_location_alt_outlined, size: 18),
              label: Text(context.tr('Add work location')),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (error != null)
          Text(
            context.tr(error),
            style: TextStyle(color: scheme.error),
          ),
        if (loading) const AppContentLoading(rows: 1),
        if (!loading && locations.isEmpty)
          Text(
            context.tr('No work locations added yet.'),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        for (final loc in locations)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.place_outlined, color: scheme.primary),
            title: Text(loc.name),
            subtitle: Text('${loc.radiusMeters}m · ${loc.latitude.toStringAsFixed(4)}, ${loc.longitude.toStringAsFixed(4)}'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: disabled ? null : () => onEdit(loc),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: disabled ? null : () => onArchive(loc),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}

Widget _chipsRow(
  BuildContext context,
  String keyPrefix,
  String selected,
  List<(String, String)> options,
  bool disabled,
  ValueChanged<String> onSelect,
) => Wrap(
  spacing: 8,
  runSpacing: 6,
  children: [
    for (final item in options)
      ChoiceChip(
        key: Key('$keyPrefix-${item.$1}'),
        label: Text(context.tr(item.$2)),
        selected: selected == item.$1,
        onSelected: disabled ? null : (_) => onSelect(item.$1),
      ),
  ],
);

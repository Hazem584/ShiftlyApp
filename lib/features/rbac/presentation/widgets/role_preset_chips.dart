import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/rbac/domain/entities/role_preset.dart';

class RolePresetChips extends StatelessWidget {
  const RolePresetChips({
    required this.presets,
    required this.onSelect,
    super.key,
  });

  final List<RolePreset> presets;
  final ValueChanged<RolePreset> onSelect;

  @override
  Widget build(BuildContext context) {
    if (presets.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.tr('Quick presets'),
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: presets
              .map(
                (preset) => ActionChip(
                  avatar: const Icon(Icons.auto_awesome, size: 16),
                  label: Text(preset.name),
                  onPressed: () => onSelect(preset),
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/theme/app_palette.dart';
import 'package:shiftly/core/widgets/surface_card.dart';
import 'package:shiftly/features/field_tracking/domain/repositories/field_tracking_repository.dart';

import 'manager_live_field_map_screen.dart';

class ManagerLiveFieldMapEntryCard extends StatelessWidget {
  const ManagerLiveFieldMapEntryCard({required this.workspaceId, super.key});

  final String workspaceId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = AppPalette.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: SurfaceCard(
        key: const Key('manager-live-field-map-entry-card'),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () {
            FieldTrackingRepository repo;
            try {
              repo = context.read<FieldTrackingRepository>();
            } catch (_) {
              return;
            }
            Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) =>
                    RepositoryProvider<FieldTrackingRepository>.value(
                      value: repo,
                      child: ManagerLiveFieldMapScreen(
                        workspaceId: workspaceId,
                      ),
                    ),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: palette.tealSoft,
                  child: Icon(
                    Icons.map_outlined,
                    size: 18,
                    color: palette.teal,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.tr('Live field map'),
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        context.tr('Active routes and client visits on shift'),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: palette.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: scheme.outline),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

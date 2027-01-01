import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/theme/app_palette.dart';
import 'package:shiftly/core/widgets/surface_card.dart';
import 'package:shiftly/features/dashboard/domain/entities/anomaly_radar_item.dart';

Widget buildAnomalyRadarCard(
  BuildContext context,
  List<AnomalyRadarItem> items,
) {
  final theme = Theme.of(context);
  final palette = AppPalette.of(context);
  return SurfaceCard(
    key: const Key('manager-anomaly-radar-card'),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(Icons.insights_rounded, size: 20, color: palette.warning),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                context.tr('Smart pattern alerts'),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Text(
              '${items.length}',
              style: theme.textTheme.labelMedium?.copyWith(
                color: palette.warning,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        for (final item in items.take(4)) _anomalyRow(context, item, palette),
      ],
    ),
  );
}

Widget _anomalyRow(
  BuildContext context,
  AnomalyRadarItem item,
  AppPalette palette,
) {
  final color = item.isHigh ? palette.error : palette.warning;
  final theme = Theme.of(context);
  return Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(
            item.isHigh
                ? Icons.gpp_maybe_outlined
                : Icons.warning_amber_rounded,
            size: 18,
            color: color,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.tr(item.title),
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                item.detail,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: palette.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

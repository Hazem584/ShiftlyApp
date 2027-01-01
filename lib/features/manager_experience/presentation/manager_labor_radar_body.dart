import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/theme/app_palette.dart';
import 'package:shiftly/core/widgets/live_pulse_dot.dart';
import 'package:shiftly/core/widgets/surface_card.dart';
import 'package:shiftly/features/dashboard/domain/entities/labor_radar_data.dart';

import 'manager_labor_radar_alert_row.dart';

Widget buildLaborRadarCard(BuildContext context, LaborRadarData data) {
  final theme = Theme.of(context);
  final scheme = theme.colorScheme;
  final palette = AppPalette.of(context);
  final locale = Localizations.localeOf(context).languageCode;
  final money = NumberFormat.currency(
    locale: locale,
    name: data.currency,
    decimalDigits: 0,
  );
  final delta = data.weekDeltaPercent;
  final deltaColor = delta == null || delta == 0
      ? palette.textSecondary
      : delta > 0
      ? scheme.error
      : palette.success;
  return SurfaceCard(
    key: const Key('manager-labor-radar-card'),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(Icons.radar_rounded, size: 20, color: scheme.primary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                context.tr('Live labor cost'),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (data.activeHeadcount > 0) ...[
              LivePulseDot(color: palette.success),
              const SizedBox(width: 6),
              Text(
                context
                    .tr('{n} on shift')
                    .replaceAll('{n}', '${data.activeHeadcount}'),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: palette.success,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Text(
                money.format(data.todayLaborCost),
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            if (delta != null)
              Text(
                '${delta > 0 ? '+' : ''}${delta.toStringAsFixed(1)}% ${context.tr('vs last week')}',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: deltaColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
          ],
        ),
        if (data.overtimeAlerts.isNotEmpty) ...[
          const Divider(height: 20),
          for (final alert in data.overtimeAlerts.take(3))
            buildLaborRadarAlertRow(context, alert, data.currency),
        ],
      ],
    ),
  );
}

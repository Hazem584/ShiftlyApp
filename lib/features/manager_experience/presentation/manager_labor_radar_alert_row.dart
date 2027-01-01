import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/dashboard/domain/entities/labor_radar_alert.dart';

Widget buildLaborRadarAlertRow(
  BuildContext context,
  LaborRadarAlert alert,
  String currency,
) {
  final scheme = Theme.of(context).colorScheme;
  final urgent = alert.isInOvertime;
  final color = urgent ? scheme.error : scheme.tertiary;
  final statusText = urgent
      ? context
            .tr('In overtime +{m}m')
            .replaceAll('{m}', '${alert.overtimeMinutesSoFar}')
      : context
            .tr('Ends in {m}m')
            .replaceAll('{m}', '${alert.minutesRemaining}');
  return Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Row(
      children: [
        Icon(
          urgent ? Icons.warning_amber_rounded : Icons.schedule_rounded,
          size: 16,
          color: color,
        ),
        const SizedBox(width: 6),
        Expanded(child: Text(alert.fullName)),
        Text(
          '$statusText · +${alert.projectedExtraHourCost.toStringAsFixed(0)} $currency/hr',
          style: Theme.of(context).textTheme.labelSmall
              ?.copyWith(color: color, fontWeight: FontWeight.w600),
        ),
      ],
    ),
  );
}

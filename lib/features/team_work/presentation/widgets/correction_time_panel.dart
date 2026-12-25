import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/utils/workspace_time.dart';
import 'package:shiftly/features/team_work/domain/team_work_models.dart';

import 'correction_request_card_helpers.dart';

class CorrectionTimePanel extends StatelessWidget {
  const CorrectionTimePanel({
    required this.request,
    required this.timezone,
    required this.label,
    required this.start,
    required this.end,
    required this.showDuration,
    super.key,
  });

  final CorrectionRequest request;
  final String timezone, label;
  final DateTime? start, end;
  final bool showDuration;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final day =
        request.operationalDate ??
        WorkspaceTime.dateKey(request.requestedIn, timezone);
    String display(DateTime? value) =>
        formatCorrectionTimeOnDay(context, value, timezone, day);
    final isReq = label == 'Requested times';
    final inChanged = isReq && start != request.originalIn;
    final outChanged = isReq && end != request.originalOut;
    final hi = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.primary,
      fontWeight: FontWeight.w700,
    );
    final duration = start == null || end == null
        ? null
        : end!.difference(start!);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          spacing: 6,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.tr(label), style: theme.textTheme.labelLarge),
            if (start == null && end == null)
              Text(context.tr('No attendance recorded'))
            else ...[
              Text(
                '${context.tr('Clock in')} · ${display(start)}',
                style: inChanged ? hi : null,
              ),
              Text(
                '${context.tr('Clock out')} · ${display(end)}',
                style: outChanged ? hi : null,
              ),
            ],
            if (showDuration && duration != null)
              Text(
                formatCorrectionDuration(
                  context,
                  duration,
                  approved: label == 'Approved times',
                ),
                style: theme.textTheme.bodySmall,
              ),
          ],
        ),
      ),
    );
  }
}

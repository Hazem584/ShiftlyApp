import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/utils/workspace_time.dart';
import 'package:shiftly/features/team_work/domain/team_work_models.dart';

import 'correction_request_card_helpers.dart';

class CorrectionRequestTimesSection extends StatelessWidget {
  const CorrectionRequestTimesSection({
    super.key,
    required this.request,
    required this.timezone,
  });

  final CorrectionRequest request;
  final String timezone;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final sections = [
        ('Original times', request.originalIn, request.originalOut, false),
        ('Requested times', request.requestedIn, request.requestedOut, true),
        if (request.approvedIn != null && request.approvedOut != null)
          ('Approved times', request.approvedIn, request.approvedOut, true),
      ];
      const gap = 12.0;
      final canCompare =
          constraints.maxWidth >= 600 &&
          MediaQuery.textScalerOf(context).scale(14) <= 21;
      final width = canCompare
          ? (constraints.maxWidth - gap * (sections.length - 1)) /
                sections.length
          : constraints.maxWidth;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final (title, start, end, showDuration) in sections)
            SizedBox(
              width: width,
              child: _timePanel(context, title, start, end, showDuration),
            ),
        ],
      );
    },
  );

  Widget _timePanel(
    BuildContext context,
    String label,
    DateTime? start,
    DateTime? end,
    bool showDuration,
  ) {
    final theme = Theme.of(context);
    final day =
        request.operationalDate ??
        WorkspaceTime.dateKey(request.requestedIn, timezone);
    String display(DateTime? value) =>
        formatCorrectionTimeOnDay(context, value, timezone, day);

    final duration = start == null || end == null
        ? null
        : end.difference(start);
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
              Text('${context.tr('Clock in')} · ${display(start)}'),
              Text('${context.tr('Clock out')} · ${display(end)}'),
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

import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/utils/workspace_time.dart';
import 'package:shiftly/features/team_work/domain/team_work_models.dart';

import 'correction_request_card_helpers.dart';

Widget buildCorrectionRequestHeader(
  BuildContext context,
  CorrectionRequest request,
  String timezone,
) {
  final theme = Theme.of(context);
  final colors = theme.colorScheme;
  final (background, foreground) = switch (request.status) {
    'APPROVED' => (colors.tertiaryContainer, colors.onTertiaryContainer),
    'REJECTED' => (colors.errorContainer, colors.onErrorContainer),
    _ => (colors.secondaryContainer, colors.onSecondaryContainer),
  };
  final date =
      request.operationalDate ??
      WorkspaceTime.dateKey(request.requestedIn, timezone);
  return Wrap(
    spacing: 12,
    runSpacing: 8,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      CircleAvatar(
        radius: 19,
        backgroundColor: colors.primaryContainer,
        foregroundColor: colors.onPrimaryContainer,
        child: const Icon(Icons.edit_calendar_outlined, size: 20),
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(request.name, style: theme.textTheme.titleMedium),
          Text(
            [date, ?request.shiftName].join(' · '),
            style: theme.textTheme.bodySmall,
          ),
          if (request.isMissingAttendance)
            Text(
              context.tr('Review missing attendance'),
              style: theme.textTheme.labelMedium,
            ),
        ],
      ),
      DecoratedBox(
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Text(
            context.tr(correctionStatusLabel(request.status)),
            style: theme.textTheme.labelLarge?.copyWith(color: foreground),
          ),
        ),
      ),
    ],
  );
}

Widget buildCorrectionRequestNotes(
  BuildContext context,
  CorrectionRequest request,
  String timezone,
) {
  final theme = Theme.of(context);
  final showNote =
      request.reviewNote?.trim().isNotEmpty == true &&
      request.reviewNote!.trim() != request.reason.trim();
  return Column(
    spacing: 6,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(context.tr('Reason'), style: theme.textTheme.labelLarge),
      if (request.isMissingAttendance)
        Text(context.tr(correctionReasonKindLabel(request.reasonKind))),
      Text(request.reason),
      if (showNote) ...[
        Text(context.tr('Review note'), style: theme.textTheme.labelLarge),
        Text(request.reviewNote!),
      ],
      if (request.reviewer != null || request.reviewedAt != null)
        Text(
          [
            if (request.reviewer case final name?)
              context.tr('Reviewed by {name}', {'name': name}),
            if (request.reviewedAt case final date?)
              formatCorrectionRequestTime(context, date, timezone),
          ].join(' · '),
          style: theme.textTheme.bodySmall,
        ),
    ],
  );
}

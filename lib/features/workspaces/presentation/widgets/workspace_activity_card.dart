import 'package:flutter/material.dart';
import 'package:shiftly/core/utils/clock_time.dart';
import 'package:shiftly/core/widgets/surface_card.dart';
import 'package:shiftly/features/workspaces/domain/entities/workspace_activity_log.dart';

Widget buildWorkspaceActivityCard(
  BuildContext context,
  WorkspaceActivityLog item,
) {
  final local = item.createdAt.toLocal();
  final locale = Localizations.localeOf(context).toString();
  final actor = item.actorName ?? item.actorEmail;
  return SurfaceCard(
    key: ValueKey('workspace-activity-${item.id}'),
    padding: EdgeInsets.zero,
    child: ListTile(
      leading: Icon(
        Icons.history_rounded,
        color: Theme.of(context).colorScheme.primary,
      ),
      title: Text(item.summary),
      subtitle: Text(
        [
          if (actor?.isNotEmpty == true) actor!,
          MaterialLocalizations.of(context).formatMediumDate(local),
          ClockTime.wallTime(local, locale: locale),
        ].join(' · '),
      ),
    ),
  );
}

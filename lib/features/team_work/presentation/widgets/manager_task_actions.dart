import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/routing/app_routes.dart';
import 'package:shiftly/core/routing/open_app_route.dart';
import 'package:shiftly/features/team_work/domain/team_work_models.dart';
import 'package:shiftly/features/team_work/domain/team_work_repository.dart';
import 'package:shiftly/features/team_work/presentation/dialogs/correction_review_dialog.dart';

Widget buildManagerTaskActions(
  BuildContext context, {
  required WorkTask task,
  required String workspaceId,
  required String timezone,
  required bool busy,
  required ValueChanged<bool> onDecision,
  required Future<void> Function() onCorrectionReviewed,
}) => Wrap(
  spacing: 8,
  runSpacing: 8,
  children: [
    if (task.kind == 'CORRECTION')
      FilledButton.tonal(
        onPressed: busy
            ? null
            : () async {
                final saved = await showDialog<bool>(
                  context: context,
                  builder: (_) => CorrectionReviewDialog(
                    repository: getIt<TeamWorkRepository>(),
                    workspaceId: workspaceId,
                    requestId: task.id,
                    timezone: timezone,
                  ),
                );
                if (saved == true && context.mounted) {
                  await onCorrectionReviewed();
                }
              },
        child: Text(context.tr('Review correction')),
      )
    else if (task.needsDecision) ...[
      FilledButton.tonal(
        onPressed: busy ? null : () => onDecision(true),
        child: Text(context.tr('Approve')),
      ),
      OutlinedButton(
        onPressed: busy ? null : () => onDecision(false),
        child: Text(context.tr('Decline')),
      ),
    ] else
      TextButton.icon(
        onPressed: () => openAppRoute(
          GoRouter.of(context),
          task.kind == 'SHIFT'
              ? AppRoutes.managerShifts
              : AppRoutes.teamRecords,
        ),
        icon: const Icon(Icons.open_in_new, size: 16),
        label: Text(context.tr('View attendance and shifts')),
      ),
  ],
);

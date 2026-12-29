import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/utils/workspace_time.dart';
import 'package:shiftly/core/widgets/motion_entry.dart';
import 'package:shiftly/features/attendance/domain/repositories/leave_request_repository.dart';

import 'leave_timeline_style.dart';

class LeaveTimeline extends StatelessWidget {
  const LeaveTimeline({
    required this.request,
    required this.timezone,
    super.key,
  });
  final LeaveRequestRecord request;
  final String timezone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    String date(DateTime d) => WorkspaceTime.dateTime(
      d,
      timezone,
      locale: Localizations.localeOf(context).toString(),
    );
    final (label, icon, color) = leaveTimelineStyle(request.status, colors);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MotionEntry(
          child: Row(
            children: [
              Icon(Icons.send_outlined, color: colors.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  context.tr('Submitted: {value1}', {
                    'value1': date(request.createdAt),
                  }),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 11),
          child: ColoredBox(
            color: colors.outlineVariant,
            child: const SizedBox(width: 2, height: 18),
          ),
        ),
        MotionEntry(
          order: 2,
          key: ValueKey(request.status),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr(label),
                      style: theme.textTheme.titleSmall?.copyWith(color: color),
                    ),
                    if (request.reviewedAt case final reviewed?)
                      Text(
                        context.tr('Reviewed: {value1}', {
                          'value1': date(reviewed),
                        }),
                      ),
                    if (request.cancelledAt case final cancelled?)
                      Text(date(cancelled)),
                    if (request.rejectionReason?.isNotEmpty == true)
                      Text(
                        context.tr('Rejection reason: {value1}', {
                          'value1': request.rejectionReason!,
                        }),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

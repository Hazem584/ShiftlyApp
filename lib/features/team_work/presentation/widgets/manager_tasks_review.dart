import 'package:flutter/material.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/network/short_ttl_cache.dart';
import 'package:shiftly/core/utils/app_haptics.dart';
import 'package:shiftly/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:shiftly/features/attendance/domain/repositories/leave_request_repository.dart';
import 'package:shiftly/features/attendance/presentation/refresh_attendance_views.dart';
import 'package:shiftly/features/team_work/domain/team_work_models.dart';
import 'package:shiftly/features/team_work/presentation/cubit/work_feed_cubit.dart';
import 'package:shiftly/features/team_work/presentation/dialogs/review_note_dialog.dart';

Future<void> reviewManagerTask(
  BuildContext context, {
  required WorkFeedCubit<WorkTask> cubit,
  required String workspaceId,
  required WorkTask task,
  required bool approve,
}) async {
  final note = approve ? null : await requestReviewNote(context);
  if (!approve && note == null) return;
  final saved = await cubit.mutate(task.id, () async {
    if (task.kind == 'ATTENDANCE') {
      final decision = approve
          ? AttendanceReviewDecision.approved
          : AttendanceReviewDecision.rejected;
      await getIt<AttendanceRepository>().reviewAttendance(
        workspaceId,
        task.id,
        decision,
        rejectionReason: note,
      );
    } else {
      final decision = approve
          ? LeaveReviewDecision.approved
          : LeaveReviewDecision.rejected;
      await getIt<LeaveRequestRepository>().review(
        workspaceId,
        task.id,
        decision,
        rejectionReason: note,
      );
    }
    ShortTtlCache.clearAll();
  });
  if (saved && context.mounted) {
    hapticMedium();
    refreshAttendanceViews(context);
  }
}

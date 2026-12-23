import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/utils/workspace_time.dart';
import 'package:shiftly/features/team_work/domain/team_work_repository.dart';

import 'attendance_decision_dialog.dart';

Future<void> recordMissingAttendance(
  AttendanceDecisionDialog widget,
  DateTime start,
  DateTime end,
  String reasonText,
) async {
  if (widget.date != null && getIt.isRegistered<TeamWorkRepository>()) {
    final d = widget.date!;
    await getIt<TeamWorkRepository>().recordAttendanceDay(
      widget.workspaceId,
      employeeMembershipId: widget.entry!.employeeMembershipId,
      assignmentId: widget.entry!.shift?.assignmentId,
      extraAuthorizationId: widget.entry!.shift?.extraAuthorizationId,
      operationalDate: WorkspaceTime.localDateKey(
        year: d.year,
        month: d.month,
        day: d.day,
      ),
      reasonKind: 'OTHER',
      clockIn: start,
      clockOut: end,
      reason: reasonText,
    );
  }
}

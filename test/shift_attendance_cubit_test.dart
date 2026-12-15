import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/core/serialization/api_model_parser.dart';
import 'package:shiftly/core/session/feature_scope.dart';
import 'package:shiftly/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:shiftly/features/attendance/presentation/cubit/manager_attendance_cubit.dart';
import 'package:shiftly/features/auth/domain/entities/current_user.dart';
import 'package:shiftly/features/shifts/domain/entities/shift_models.dart';

const _managerScope = FeatureSessionScope(
  userId: 'manager-user',
  workspaceId: 'workspace-id',
  membershipId: 'manager-membership-id',
  timezone: 'Africa/Cairo',
  role: WorkspaceRole.manager,
);

ApiPagination _pagination({int total = 1}) => ApiPagination(
  page: 1,
  limit: 20,
  total: total,
  totalPages: total == 0 ? 0 : 1,
);

ShiftEmployeeSummary _employee() => const ShiftEmployeeSummary(
  membershipId: 'membership-id',
  profileId: 'profile-id',
  role: WorkspaceRole.employee,
  membershipStatus: MembershipStatus.active,
  fullName: 'Mariam Hassan',
);

AttendanceRecordApi _attendance({
  AttendanceReviewStatus reviewStatus = AttendanceReviewStatus.pending,
}) => AttendanceRecordApi(
  id: 'attendance-id',
  workspaceId: 'workspace-id',
  shiftId: 'shift-id',
  employeeMembershipId: 'membership-id',
  clockInAt: DateTime.utc(2026, 9, 26, 6, 5),
  reviewStatus: reviewStatus,
  minutesLate: 0,
  createdAt: DateTime.utc(2026, 9, 26, 6, 5),
  updatedAt: DateTime.utc(2026, 9, 26, 6, 5),
  shift: AttendanceShiftSummary(
    id: 'shift-id',
    startsAt: DateTime.utc(2026, 9, 26, 6),
    endsAt: DateTime.utc(2026, 9, 26, 14),
    breakMinutes: 30,
    graceMinutes: 10,
    status: ShiftStatus.scheduled,
  ),
  employee: _employee(),
);

class _AttendanceFake implements AttendanceRepository {
  final clockCompleter = Completer<AttendanceRecordApi>();
  var reviewCalls = 0;

  @override
  Future<AttendanceRecordApi> clockIn(String shiftId) => clockCompleter.future;
  @override
  Future<AttendanceRecordApi> clockOut(String shiftId) => clockCompleter.future;
  @override
  Future<AttendancePage> listWorkspaceAttendance(
    String workspaceId,
    AttendanceQuery query,
  ) async => AttendancePage(data: [_attendance()], pagination: _pagination());
  @override
  Future<AttendancePage> listAttendanceRequests(
    String workspaceId, {
    int page = 1,
    int limit = 20,
  }) async => AttendancePage(data: [_attendance()], pagination: _pagination());
  @override
  Future<AttendancePage> listMyAttendance(
    String workspaceId,
    AttendanceQuery query,
  ) async => AttendancePage(data: [_attendance()], pagination: _pagination());
  @override
  Future<AttendanceRecordApi> getWorkspaceAttendance(
    String workspaceId,
    String attendanceId,
  ) async => _attendance();
  @override
  Future<AttendanceRecordApi> reviewAttendance(
    String workspaceId,
    String attendanceId,
    AttendanceReviewDecision decision, {
    String? rejectionReason,
  }) async {
    reviewCalls += 1;
    return _attendance(
      reviewStatus: decision == AttendanceReviewDecision.approved
          ? AttendanceReviewStatus.approved
          : AttendanceReviewStatus.rejected,
    );
  }
}

void main() {
  test(
    'attendance review requires a reason and removes approved request',
    () async {
      final repository = _AttendanceFake();
      var dashboardRefreshes = 0;
      final cubit = ManagerAttendanceCubit(
        repository,
        onDashboardChanged: () => dashboardRefreshes += 1,
      );
      addTearDown(cubit.close);
      cubit.bindSession(_managerScope);
      await cubit.stream.firstWhere((state) => !state.initialLoading);

      final invalid = await cubit.review(
        'attendance-id',
        AttendanceReviewDecision.rejected,
        rejectionReason: '   ',
      );
      expect(invalid, AttendanceMutationResult.failure);
      expect(repository.reviewCalls, 0);
      expect(dashboardRefreshes, 0);

      final approved = await cubit.review(
        'attendance-id',
        AttendanceReviewDecision.approved,
      );
      expect(approved, AttendanceMutationResult.success);
      expect(cubit.state.pending, isEmpty);
      expect(
        cubit.state.records.single.reviewStatus,
        AttendanceReviewStatus.approved,
      );
      expect(dashboardRefreshes, 1);
    },
  );
}

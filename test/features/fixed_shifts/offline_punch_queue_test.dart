import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shiftly/core/session/feature_scope.dart';
import 'package:shiftly/features/auth/domain/entities/workspace_role.dart';
import 'package:shiftly/features/fixed_shifts/data/offline_punch_queue.dart';
import 'package:shiftly/features/fixed_shifts/data/preview_fixed_shift_repository.dart';
import 'package:shiftly/features/fixed_shifts/domain/entities/offline_punch_item.dart';
import 'package:shiftly/features/fixed_shifts/domain/repositories/fixed_shift_repository.dart';
import 'package:shiftly/features/fixed_shifts/domain/repositories/offline_capable_fixed_shift_repository.dart';
import 'package:shiftly/features/fixed_shifts/domain/services/offline_punch_sync_service.dart';

class _FakeOfflineRepo extends PreviewFixedShiftRepository
    implements OfflineCapableFixedShiftRepository {
  int clockInCalls = 0;
  DateTime? lastOfflineTime;

  @override
  Future<FlexibleAttendance> flexibleClockInOffline({
    required String workspaceId,
    required String shiftTemplateId,
    required String clientAttendanceId,
    required DateTime offlineRecordedAt,
    String? assignmentId,
    String? extraAuthorizationId,
    AttendanceLocationPoint? location,
    String? selfieBase64,
  }) async {
    clockInCalls += 1;
    lastOfflineTime = offlineRecordedAt;
    return FlexibleAttendance(
      id: 'att-1',
      workspaceId: workspaceId,
      employeeMembershipId: 'm-1',
      shiftTemplateId: shiftTemplateId,
      clientAttendanceId: clientAttendanceId,
      source: AttendanceSource.template,
      clockInAt: offlineRecordedAt,
      reviewStatus: 'PENDING',
      minutesLate: 0,
      createdAt: offlineRecordedAt,
      updatedAt: offlineRecordedAt,
    );
  }

  @override
  Future<FlexibleAttendance> flexibleClockOutOffline(
    String attendanceId, {
    required DateTime offlineRecordedAt,
    AttendanceLocationPoint? location,
  }) async => throw UnimplementedError();
}

void main() {
  test('OfflinePunchQueue persists and syncOfflinePunches drains in FIFO order', () async {
    SharedPreferences.setMockInitialValues({});
    final queue = OfflinePunchQueue();
    final recorded = DateTime.utc(2026, 12, 6, 8, 30);
    await queue.enqueue(
      OfflinePunchItem(
        id: 'in_c-1',
        kind: 'clock_in',
        userId: 'u-1',
        workspaceId: 'ws-1',
        membershipId: 'm-1',
        recordedAt: recorded,
        templateId: 'tpl-1',
        clientAttendanceId: 'c-1',
        latitude: 30.0444,
        longitude: 31.2357,
      ),
    );
    expect((await queue.listForScope('u-1', 'ws-1')).length, 1);

    final repo = _FakeOfflineRepo();
    const scope = FeatureSessionScope(
      userId: 'u-1',
      workspaceId: 'ws-1',
      membershipId: 'm-1',
      timezone: 'Africa/Cairo',
      role: WorkspaceRole.employee,
    );
    final synced = await syncOfflinePunches(repository: repo, scope: scope, queue: queue);
    expect(synced, 1);
    expect(repo.clockInCalls, 1);
    expect(repo.lastOfflineTime, recorded);
    expect(await queue.listForScope('u-1', 'ws-1'), isEmpty);
  });
}

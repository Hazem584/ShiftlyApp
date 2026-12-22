import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shiftly/core/error/api_exception.dart';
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
  String? lastSelfie;
  AttendanceLocationPoint? lastLocation;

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
    lastSelfie = selfieBase64;
    lastLocation = location;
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
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'offline clock-in sync sends the original timestamp, GPS and selfie',
    () async {
      SharedPreferences.setMockInitialValues({});
      FlutterSecureStorage.setMockInitialValues({});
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
          hasSelfie: true,
          latitude: 30.0444,
          longitude: 31.2357,
        ),
        selfieBase64: 'fake-photo',
      );
      final preferences = await SharedPreferences.getInstance();
      expect(
        preferences.getString('shiftly_offline_punch_queue_v1'),
        isNot(contains('fake-photo')),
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
      final synced = await syncOfflinePunches(
        repository: repo,
        scope: scope,
        queue: queue,
      );
      expect(synced, 1);
      expect(repo.clockInCalls, 1);
      expect(repo.lastOfflineTime, recorded);
      expect(repo.lastLocation?.latitude, 30.0444);
      expect(repo.lastSelfie, 'fake-photo');
      expect(await queue.readSelfie('in_c-1'), isNull);
      expect(await queue.listForScope('u-1', 'ws-1'), isEmpty);
    },
  );

  test(
    '403 and 413 mark punch rejected and continue syncing subsequent items',
    () async {
      SharedPreferences.setMockInitialValues({});
      FlutterSecureStorage.setMockInitialValues({});
      final queue = OfflinePunchQueue();
      const scope = FeatureSessionScope(
        userId: 'u-1',
        workspaceId: 'ws-1',
        membershipId: 'm-1',
        timezone: 'Africa/Cairo',
        role: WorkspaceRole.employee,
      );
      for (final (id, cid, offset) in [
        ('in_403', 'c-403', 0),
        ('in_413', 'c-413', 1),
        ('in_ok', 'c-ok', 2),
      ]) {
        await queue.enqueue(
          OfflinePunchItem(
            id: id,
            kind: 'clock_in',
            userId: 'u-1',
            workspaceId: 'ws-1',
            membershipId: 'm-1',
            recordedAt: DateTime.utc(2026, 12, 6, 8, 30 + offset),
            templateId: 'tpl-1',
            clientAttendanceId: cid,
          ),
        );
      }
      final repo = _StatusOfflineRepo({
        'c-403': 403,
        'c-413': 413,
      });
      final synced = await syncOfflinePunches(
        repository: repo,
        scope: scope,
        queue: queue,
      );
      expect(synced, 1);
      final remaining = await queue.listForScope('u-1', 'ws-1');
      expect(remaining.map((e) => (e.id, e.rejected)), [
        ('in_403', true),
        ('in_413', true),
      ]);
    },
  );
}

class _StatusOfflineRepo extends _FakeOfflineRepo {
  _StatusOfflineRepo(this.errorsByClientId);
  final Map<String, int> errorsByClientId;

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
    final status = errorsByClientId[clientAttendanceId];
    if (status != null) {
      throw ApiException(statusCode: status, message: 'Rejected $status');
    }
    return super.flexibleClockInOffline(
      workspaceId: workspaceId,
      shiftTemplateId: shiftTemplateId,
      clientAttendanceId: clientAttendanceId,
      offlineRecordedAt: offlineRecordedAt,
      assignmentId: assignmentId,
      extraAuthorizationId: extraAuthorizationId,
      location: location,
      selfieBase64: selfieBase64,
    );
  }
}

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/error/api_exception.dart';
import 'package:shiftly/core/error/failure.dart';
import 'package:shiftly/core/session/feature_scope.dart';
import 'package:shiftly/features/auth/domain/entities/workspace_role.dart';
import 'package:shiftly/features/fixed_shifts/data/offline_punch_queue.dart';
import 'package:shiftly/features/fixed_shifts/data/preview_fixed_shift_repository.dart';
import 'package:shiftly/features/fixed_shifts/domain/repositories/fixed_shift_repository.dart';
import 'package:shiftly/features/fixed_shifts/domain/repositories/offline_capable_fixed_shift_repository.dart';
import 'package:shiftly/features/fixed_shifts/domain/repositories/offline_punch_store.dart';
import 'package:shiftly/features/fixed_shifts/presentation/cubit/fixed_shifts_cubit.dart';

class _DelayedClockOutRepository extends PreviewFixedShiftRepository
    implements OfflineCapableFixedShiftRepository {
  final started = Completer<void>();
  final response = Completer<FlexibleAttendance>();

  @override
  Future<FlexibleAttendance> getCurrentAttendance(String workspaceId) async {
    final clockIn = DateTime.utc(2026, 12, 6, 8);
    return FlexibleAttendance(
      id: 'attendance',
      workspaceId: workspaceId,
      employeeMembershipId: 'member',
      source: AttendanceSource.template,
      classification: AttendanceClassification.onTime,
      clockInAt: clockIn,
      minutesLate: 0,
      createdAt: clockIn,
      updatedAt: clockIn,
    );
  }

  @override
  Future<FlexibleAttendance> flexibleClockOut(
    String attendanceId, {
    AttendanceLocationPoint? location,
    String? deviceId,
    String? deviceName,
  }) {
    started.complete();
    return response.future;
  }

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
  }) async => throw UnsupportedError('Unexpected clock-in.');

  @override
  Future<FlexibleAttendance> flexibleClockOutOffline(
    String attendanceId, {
    required DateTime offlineRecordedAt,
    AttendanceLocationPoint? location,
  }) async => throw UnsupportedError('Unexpected replay.');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'offline clock-out records the time before the request times out',
    () async {
      SharedPreferences.setMockInitialValues({});
      final queue = OfflinePunchQueue();
      getIt.registerSingleton<OfflinePunchStore>(queue);
      addTearDown(() => getIt.unregister<OfflinePunchStore>());
      final repository = _DelayedClockOutRepository();
      final original = DateTime.utc(2026, 12, 6, 17);
      var now = original;
      final cubit = FlexibleAttendanceCubit(repository, now: () => now);
      addTearDown(cubit.close);
      cubit.bindSession(
        const FeatureSessionScope(
          userId: 'user',
          workspaceId: 'workspace',
          membershipId: 'member',
          timezone: 'Africa/Cairo',
          role: WorkspaceRole.employee,
        ),
      );
      await cubit.load();

      final clockOut = cubit.clockOut();
      await repository.started.future;
      now = original.add(const Duration(minutes: 2));
      repository.response.completeError(
        const ApiException(
          message: 'Request timed out.',
          kind: FailureKind.timeout,
        ),
      );
      expect(await clockOut, FixedShiftMutationResult.queued);
      expect(cubit.state.clockOutQueued, isTrue);
      expect(await cubit.clockOut(), FixedShiftMutationResult.queued);
      expect(cubit.state.offlinePending, 1);

      expect(
        (await queue.listForScope('user', 'workspace')).single.recordedAt,
        original,
      );
    },
  );
}

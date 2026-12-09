import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/error/api_exception.dart';
import 'package:shiftly/core/error/failure.dart';
import 'package:shiftly/core/session/feature_scope.dart';
import 'package:shiftly/features/fixed_shifts/domain/entities/offline_punch_item.dart';
import 'package:shiftly/features/fixed_shifts/domain/repositories/fixed_shift_repository.dart';
import 'package:shiftly/features/fixed_shifts/domain/repositories/offline_punch_store.dart';

bool isOfflineRetryableError(Object error) =>
    error is ApiException &&
    (error.kind == FailureKind.network || error.kind == FailureKind.timeout);

Future<bool> enqueueOfflineClockInIfNetworkError({
  required Object error,
  required FeatureSessionScope scope,
  required PendingClockIn pending,
  required DateTime recordedAt,
  AttendanceLocationPoint? location,
  String? selfieBase64,
  OfflinePunchStore? queue,
}) async {
  final store =
      queue ??
      (getIt.isRegistered<OfflinePunchStore>()
          ? getIt<OfflinePunchStore>()
          : null);
  if (!isOfflineRetryableError(error) || store == null) return false;
  await store.enqueue(
    OfflinePunchItem(
      id: 'in_${pending.clientAttendanceId}',
      kind: 'clock_in',
      hasSelfie: selfieBase64 != null,
      userId: scope.userId,
      workspaceId: scope.workspaceId,
      membershipId: scope.membershipId,
      recordedAt: recordedAt.toUtc(),
      templateId: pending.templateId,
      clientAttendanceId: pending.clientAttendanceId,
      assignmentId: pending.assignmentId,
      extraAuthorizationId: pending.extraAuthorizationId,
      latitude: location?.latitude,
      longitude: location?.longitude,
      accuracyMeters: location?.accuracyMeters,
      isMocked: location?.isMocked,
    ),
    selfieBase64: selfieBase64,
  );
  return true;
}

Future<void> clearRejectedOfflinePunchesForScope(
  FeatureSessionScope scope, {
  OfflinePunchStore? queue,
}) async {
  final store =
      queue ??
      (getIt.isRegistered<OfflinePunchStore>()
          ? getIt<OfflinePunchStore>()
          : null);
  if (store != null) await store.clearRejected(scope.userId, scope.workspaceId);
}

Future<bool> enqueueOfflineClockOutIfNetworkError({
  required Object error,
  required FeatureSessionScope scope,
  required String attendanceId,
  required DateTime recordedAt,
  AttendanceLocationPoint? location,
  OfflinePunchStore? queue,
}) async {
  final store =
      queue ??
      (getIt.isRegistered<OfflinePunchStore>()
          ? getIt<OfflinePunchStore>()
          : null);
  if (!isOfflineRetryableError(error) || store == null) return false;
  await store.enqueue(
    OfflinePunchItem(
      id: 'out_$attendanceId',
      kind: 'clock_out',
      userId: scope.userId,
      workspaceId: scope.workspaceId,
      membershipId: scope.membershipId,
      recordedAt: recordedAt.toUtc(),
      attendanceId: attendanceId,
      latitude: location?.latitude,
      longitude: location?.longitude,
      accuracyMeters: location?.accuracyMeters,
      isMocked: location?.isMocked,
    ),
  );
  return true;
}

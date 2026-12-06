import 'package:shiftly/core/error/api_exception.dart';
import 'package:shiftly/core/error/failure.dart';
import 'package:shiftly/core/session/feature_scope.dart';
import 'package:shiftly/features/fixed_shifts/data/offline_punch_queue.dart';
import 'package:shiftly/features/fixed_shifts/domain/entities/offline_punch_item.dart';
import 'package:shiftly/features/fixed_shifts/domain/repositories/fixed_shift_repository.dart';

bool isOfflineRetryableError(Object error) =>
    error is ApiException &&
    (error.kind == FailureKind.network || error.kind == FailureKind.timeout);

Future<bool> enqueueOfflineClockInIfNetworkError({
  required Object error,
  required FeatureSessionScope scope,
  required PendingClockIn pending,
  required DateTime recordedAt,
  AttendanceLocationPoint? location,
  OfflinePunchQueue? queue,
}) async {
  if (!isOfflineRetryableError(error)) return false;
  await (queue ?? OfflinePunchQueue()).enqueue(
    OfflinePunchItem(
      id: 'in_${pending.clientAttendanceId}',
      kind: 'clock_in',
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
  );
  return true;
}

Future<bool> enqueueOfflineClockOutIfNetworkError({
  required Object error,
  required FeatureSessionScope scope,
  required String attendanceId,
  required DateTime recordedAt,
  AttendanceLocationPoint? location,
  OfflinePunchQueue? queue,
}) async {
  if (!isOfflineRetryableError(error)) return false;
  await (queue ?? OfflinePunchQueue()).enqueue(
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

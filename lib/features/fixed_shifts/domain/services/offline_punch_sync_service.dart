import 'package:shiftly/core/error/api_exception.dart';
import 'package:shiftly/core/session/feature_scope.dart';
import 'package:shiftly/features/fixed_shifts/domain/entities/offline_punch_item.dart';
import 'package:shiftly/features/fixed_shifts/domain/repositories/fixed_shift_repository.dart';
import 'package:shiftly/features/fixed_shifts/domain/repositories/offline_capable_fixed_shift_repository.dart';
import 'package:shiftly/features/fixed_shifts/domain/repositories/offline_punch_store.dart';

Future<int> syncOfflinePunches({
  required FixedShiftRepository repository,
  required FeatureSessionScope scope,
  required OfflinePunchStore queue,
  bool Function()? isCurrent,
}) async {
  if (repository is! OfflineCapableFixedShiftRepository) return 0;
  final items = await queue.listForScope(scope.userId, scope.workspaceId);
  var synced = 0;
  for (final item in items) {
    if (isCurrent?.call() == false) break;
    if (item.membershipId != scope.membershipId || item.rejected) continue;
    try {
      await _dispatchPunch(repository, item, queue, isCurrent);
    } on ApiException catch (error) {
      if (!const {400, 403, 404, 409, 413, 422}.contains(error.statusCode)) {
        break;
      }
      await _clearClockInIntent(repository, item);
      await queue.enqueue(
        OfflinePunchItem.fromJson({...item.toJson(), 'rejected': true}),
      );
      continue;
    }
    await _clearClockInIntent(repository, item);
    await queue.removeById(item.id);
    synced++;
  }
  return synced;
}

Future<void> _clearClockInIntent(
  FixedShiftRepository repository,
  OfflinePunchItem item,
) async {
  if (item.kind != 'clock_in' || item.templateId == null) return;
  final intent = await repository.loadPendingClockIn(
    userId: item.userId,
    workspaceId: item.workspaceId,
    membershipId: item.membershipId,
    templateId: item.templateId!,
  );
  if (intent != null && intent.clientAttendanceId == item.clientAttendanceId) {
    await repository.clearPendingClockIn(intent);
  }
}

Future<void> _dispatchPunch(
  OfflineCapableFixedShiftRepository repository,
  OfflinePunchItem item,
  OfflinePunchStore queue,
  bool Function()? isCurrent,
) async {
  if (item.kind == 'clock_in' &&
      item.templateId != null &&
      item.clientAttendanceId != null) {
    final selfie = item.hasSelfie ? await queue.readSelfie(item.id) : null;
    if (isCurrent?.call() == false) {
      throw const ApiException(message: 'Attendance session changed.');
    }
    if (item.hasSelfie && (selfie == null || selfie.isEmpty)) {
      throw const ApiException(
        statusCode: 422,
        message: 'Saved selfie unavailable.',
      );
    }
    await repository.flexibleClockInOffline(
      workspaceId: item.workspaceId,
      shiftTemplateId: item.templateId!,
      clientAttendanceId: item.clientAttendanceId!,
      offlineRecordedAt: item.recordedAt,
      assignmentId: item.assignmentId,
      extraAuthorizationId: item.extraAuthorizationId,
      location: item.toLocation,
      selfieBase64: selfie,
    );
  } else if (item.kind == 'clock_out' && item.attendanceId != null) {
    await repository.flexibleClockOutOffline(
      item.attendanceId!,
      offlineRecordedAt: item.recordedAt,
      location: item.toLocation,
    );
  } else {
    throw const ApiException(statusCode: 422, message: 'Invalid saved punch.');
  }
}

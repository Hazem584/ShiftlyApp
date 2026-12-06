import 'package:shiftly/core/error/api_exception.dart';
import 'package:shiftly/core/error/failure.dart';
import 'package:shiftly/core/session/feature_scope.dart';
import 'package:shiftly/features/fixed_shifts/domain/entities/offline_punch_item.dart';
import 'package:shiftly/features/fixed_shifts/domain/repositories/fixed_shift_repository.dart';
import 'package:shiftly/features/fixed_shifts/domain/repositories/offline_capable_fixed_shift_repository.dart';
import 'package:shiftly/features/fixed_shifts/domain/repositories/offline_punch_store.dart';

Future<int> syncOfflinePunches({
  required FixedShiftRepository repository,
  required FeatureSessionScope scope,
  required OfflinePunchStore queue,
}) async {
  final items = await queue.listForScope(scope.userId, scope.workspaceId);
  if (items.isEmpty) return 0;

  var synced = 0;
  for (final item in items) {
    try {
      await _dispatchPunch(repository, item);
      await queue.removeById(item.id);
      synced += 1;
    } catch (error) {
      if (_isConnectivityError(error)) break;
      if (_isPermanentClientError(error)) {
        await queue.removeById(item.id);
        continue;
      }
      break;
    }
  }
  return synced;
}

Future<void> _dispatchPunch(
  FixedShiftRepository repository,
  OfflinePunchItem item,
) async {
  final loc = item.toLocation;
  if (item.kind == 'clock_in' &&
      item.templateId != null &&
      item.clientAttendanceId != null) {
    if (repository is OfflineCapableFixedShiftRepository) {
      await repository.flexibleClockInOffline(
        workspaceId: item.workspaceId,
        shiftTemplateId: item.templateId!,
        clientAttendanceId: item.clientAttendanceId!,
        offlineRecordedAt: item.recordedAt,
        assignmentId: item.assignmentId,
        extraAuthorizationId: item.extraAuthorizationId,
        location: loc,
      );
    } else {
      await repository.flexibleClockIn(
        workspaceId: item.workspaceId,
        shiftTemplateId: item.templateId!,
        clientAttendanceId: item.clientAttendanceId!,
        assignmentId: item.assignmentId,
        extraAuthorizationId: item.extraAuthorizationId,
        location: loc,
      );
    }
  } else if (item.kind == 'clock_out' && item.attendanceId != null) {
    if (repository is OfflineCapableFixedShiftRepository) {
      await repository.flexibleClockOutOffline(
        item.attendanceId!,
        offlineRecordedAt: item.recordedAt,
        location: loc,
      );
    } else {
      await repository.flexibleClockOut(item.attendanceId!, location: loc);
    }
  }
}

bool _isConnectivityError(Object error) =>
    error is ApiException &&
    (error.kind == FailureKind.network || error.kind == FailureKind.timeout);

bool _isPermanentClientError(Object error) =>
    error is ApiException &&
    error.statusCode != null &&
    error.statusCode! >= 400 &&
    error.statusCode! < 500 &&
    error.statusCode != 408 &&
    error.statusCode != 429;

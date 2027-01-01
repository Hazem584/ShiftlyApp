import 'dart:async';

import 'package:shiftly/core/models/attendance_location_point.dart';
import 'package:shiftly/features/fixed_shifts/domain/repositories/offline_capable_fixed_shift_repository.dart';
import 'package:shiftly/features/fixed_shifts/presentation/cubit/fixed_shift_cubit_helpers.dart';
import 'package:shiftly/features/fixed_shifts/presentation/cubit/fixed_shifts_cubit.dart';
import 'package:shiftly/features/fixed_shifts/presentation/cubit/flexible_attendance_host.dart';
import 'package:shiftly/features/fixed_shifts/presentation/cubit/offline_punch_enqueue_helper.dart';

export 'refresh_after_attendance_mutation.dart';

Future<FixedShiftMutationResult> performFlexibleClockOut(
  FlexibleAttendanceHost host,
) async {
  final scope = host.scope;
  final active = host.state.current;
  if (scope == null || active == null) return FixedShiftMutationResult.failure;
  if (!active.isActionable || !active.isOpen) {
    return FixedShiftMutationResult.failure;
  }
  if (host.state.clockOutQueued) return FixedShiftMutationResult.queued;
  if (host.busy) return FixedShiftMutationResult.busy;
  final revision = host.beginMutation();
  final generation = host.generation;
  bool isCurrent() => host.current(scope, generation, revision);
  host.emitState(
    host.state.copyWith(
      clockingOut: true,
      loading: false,
      refreshing: false,
      clearFailure: true,
    ),
  );
  final recordedAt = host.now();
  AttendanceLocationPoint? location;
  try {
    location = await host.readLocation(requiredForPunch: false);
    if (!isCurrent()) return FixedShiftMutationResult.stale;
    final device = await host.readDeviceInfo();
    final repo = host.repository;
    final canonical = await repo.flexibleClockOut(
      active.id,
      location: location,
      deviceId: device?.id,
      deviceName: device?.name,
    );
    if (!isCurrent()) return FixedShiftMutationResult.stale;
    if (canonical.id != active.id ||
        canonical.workspaceId != scope.workspaceId ||
        canonical.employeeMembershipId != scope.membershipId ||
        canonical.clockOutAt == null) {
      throw const FormatException('Invalid clock-out response');
    }
    host.emitState(
      host.state.copyWith(
        current: canonical,
        clockingOut: false,
        recoveryBlocked: true,
      ),
    );
    unawaited(host.refreshAfterMutation(scope, generation, revision));
    return FixedShiftMutationResult.success;
  } catch (error) {
    if (isCurrent()) {
      var queued = false;
      if (host.repository is OfflineCapableFixedShiftRepository) {
        try {
          queued = await enqueueOfflineClockOutIfNetworkError(
            error: error,
            scope: scope,
            attendanceId: active.id,
            recordedAt: recordedAt,
            location: location,
          );
        } catch (_) {}
      }
      if (!isCurrent()) return FixedShiftMutationResult.stale;
      if (queued) {
        host.emitState(
          host.state.copyWith(
            clockingOut: false,
            clearFailure: true,
            pendingClockOutIds: {...host.state.pendingClockOutIds, active.id},
            offlinePending: host.state.offlinePending + 1,
          ),
        );
        return FixedShiftMutationResult.queued;
      }
      host.emitState(
        host.state.copyWith(
          clockingOut: false,
          failure: fixedShiftFailure(error, 'Unable to clock out.'),
        ),
      );
    }
    return FixedShiftMutationResult.failure;
  } finally {
    host.release(scope, generation, revision);
  }
}

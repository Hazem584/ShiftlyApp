import 'dart:async';

import 'package:shiftly/core/error/api_exception.dart';
import 'package:shiftly/core/error/failure.dart';
import 'package:shiftly/core/location/geofence_precheck.dart';
import 'package:shiftly/core/session/feature_scope.dart';
import 'package:shiftly/features/fixed_shifts/domain/repositories/fixed_shift_repository.dart';
import 'package:shiftly/features/fixed_shifts/domain/repositories/offline_capable_fixed_shift_repository.dart';
import 'package:shiftly/features/fixed_shifts/presentation/cubit/fixed_shifts_cubit.dart';
import 'package:shiftly/features/fixed_shifts/presentation/cubit/flexible_attendance_host.dart';
import 'package:shiftly/features/fixed_shifts/presentation/cubit/flexible_clock_in_helpers.dart';
import 'package:shiftly/features/fixed_shifts/presentation/cubit/offline_punch_enqueue_helper.dart';

Future<FixedShiftMutationResult> submitPendingClockIn(
  FlexibleAttendanceHost host,
  FeatureSessionScope scope,
  int generation,
  int revision,
  PendingClockIn pending, {
  FlexibleAttendance? recovered,
}) async {
  AttendanceLocationPoint? capturedLocation;
  String? selfieBase64;
  DateTime? recordedAt;
  try {
    final location = recovered == null
        ? await host.readLocation(requiredForPunch: true)
        : null;
    capturedLocation = location;
    if (!host.current(scope, generation, revision)) {
      return FixedShiftMutationResult.stale;
    }
    if (recovered == null) {
      final elig = host.state.eligibility;
      final occ = elig?.authorizedOccurrences
          .where((o) => o.template.id == pending.templateId)
          .firstOrNull;
      validateGeofenceBeforeSelfie(
        geofenceMode: elig?.geofenceMode ?? 'OFF',
        location: location,
        workLocations: elig?.workLocations ?? const [],
        requiredWorkLocationId: occ?.template.workLocationId,
      );
    }
    selfieBase64 = recovered == null ? await host.readSelfie() : null;
    if (!host.current(scope, generation, revision)) {
      return FixedShiftMutationResult.stale;
    }
    if (recovered == null) {
      recordedAt = host.now();
      if (host.state.eligibility?.cached == true) {
        throw const ApiException(message: 'Offline', kind: FailureKind.network);
      }
    }
    final device = recovered == null ? await host.readDeviceInfo() : null;
    final canonical =
        recovered ??
        await host.repository.flexibleClockIn(
          workspaceId: pending.workspaceId,
          shiftTemplateId: pending.templateId,
          clientAttendanceId: pending.clientAttendanceId,
          assignmentId: pending.assignmentId,
          extraAuthorizationId: pending.extraAuthorizationId,
          location: location,
          selfieBase64: selfieBase64,
          deviceId: device?.id,
          deviceName: device?.name,
          livenessVerified: host.lastSelfieLivenessVerified,
        );
    if (!host.current(scope, generation, revision)) {
      return FixedShiftMutationResult.stale;
    }
    if (canonical.workspaceId != scope.workspaceId ||
        canonical.employeeMembershipId != scope.membershipId ||
        canonical.shiftTemplateId != pending.templateId ||
        canonical.clientAttendanceId != pending.clientAttendanceId ||
        canonical.occurrenceKind != pending.occurrenceKind ||
        canonical.assignmentId != pending.assignmentId ||
        canonical.extraAuthorizationId != pending.extraAuthorizationId ||
        canonical.operationalDate != pending.operationalDate) {
      throw const FormatException('Invalid canonical attendance');
    }
    host.consumed.add(
      '${pending.occurrenceKind}|${pending.templateId}|${pending.assignmentId}|${pending.extraAuthorizationId}|${pending.operationalDate}',
    );
    host.emitState(
      host.state.copyWith(
        current: canonical,
        clearSubmitting: true,
        loading: false,
        refreshing: false,
        clearFailure: true,
      ),
    );
    try {
      await host.repository.clearPendingClockIn(pending);
      if (host.current(scope, generation, revision)) {
        host.emitState(
          host.state.copyWith(
            clearRecovery: true,
            recoveryBlocked: host.state.legacyReviewRequired,
          ),
        );
      }
    } catch (_) {}
    if (host.current(scope, generation, revision)) {
      unawaited(host.refreshAfterMutation(scope, generation, revision));
    }
    return FixedShiftMutationResult.success;
  } catch (error) {
    if (recordedAt != null &&
        host.repository is OfflineCapableFixedShiftRepository &&
        host.current(scope, generation, revision)) {
      try {
        final queued = await enqueueOfflineClockInIfNetworkError(
          error: error,
          scope: scope,
          pending: pending,
          recordedAt: recordedAt,
          location: capturedLocation,
          selfieBase64: selfieBase64,
        );
        if (!host.current(scope, generation, revision)) {
          return FixedShiftMutationResult.stale;
        }
        if (queued) {
          host.emitState(
            host.state.copyWith(
              clearSubmitting: true,
              clearFailure: true,
              offlinePending: host.state.offlinePending + 1,
            ),
          );
          return FixedShiftMutationResult.queued;
        }
      } catch (_) {}
    }
    return handlePendingClockInSubmissionError(
      host,
      scope,
      generation,
      revision,
      pending,
      error,
    );
  }
}

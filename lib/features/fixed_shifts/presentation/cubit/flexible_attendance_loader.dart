import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/features/fixed_shifts/domain/repositories/fixed_shift_repository.dart';
import 'package:shiftly/features/fixed_shifts/domain/repositories/offline_capable_fixed_shift_repository.dart';
import 'package:shiftly/features/fixed_shifts/domain/repositories/offline_punch_store.dart';
import 'package:shiftly/features/fixed_shifts/domain/services/offline_punch_sync_service.dart';
import 'package:shiftly/features/fixed_shifts/presentation/cubit/fixed_shift_cubit_helpers.dart';
import 'package:shiftly/features/fixed_shifts/presentation/cubit/fixed_shifts_cubit.dart';
import 'package:shiftly/features/fixed_shifts/presentation/cubit/flexible_attendance_host.dart';
import 'package:shiftly/features/fixed_shifts/presentation/cubit/flexible_attendance_restorer.dart';

Future<void> loadFlexibleAttendance(
  FlexibleAttendanceHost host, {
  required bool refresh,
  required int revision,
}) async {
  final scope = host.scope;
  if (scope == null || host.busy) return;
  final generation = host.generation;
  final previous = host.state;
  host.emitState(
    previous.copyWith(
      loading: previous.eligibility == null,
      refreshing: refresh,
      recoveryBlocked: true,
      clearFailure: true,
    ),
  );
  try {
    if (host.repository is OfflineCapableFixedShiftRepository &&
        getIt.isRegistered<OfflinePunchStore>()) {
      try {
        await syncOfflinePunches(
          repository: host.repository,
          scope: scope,
          queue: getIt<OfflinePunchStore>(),
          isCurrent: () => host.current(scope, generation, revision),
        );
      } catch (error) {
        if (host.current(scope, generation, revision)) {
          host.emitState(
            host.state.copyWith(
              failure: fixedShiftFailure(
                error,
                'Unable to sync offline attendance.',
              ),
            ),
          );
        }
      }
      final items = await getIt<OfflinePunchStore>().listForScope(
        scope.userId,
        scope.workspaceId,
      );
      if (!host.current(scope, generation, revision)) return;
      final matching = items.where(
        (item) => item.membershipId == scope.membershipId,
      );
      host.emitState(
        host.state.copyWith(
          offlinePending: matching.where((item) => !item.rejected).length,
          offlineRejected: matching.where((item) => item.rejected).length,
        ),
      );
    }
    final values = await Future.wait<Object?>([
      restoreFlexibleAttendance(host, scope, generation, revision),
      host.repository.getEligibility(scope.workspaceId),
      host.repository.listMyTemplates(scope.workspaceId).then<void>((page) {
        if (!host.current(scope, generation, revision)) return;
        if (page.data.any((item) => item.workspaceId != scope.workspaceId)) {
          throw const FormatException('Cross-scope schedule');
        }
        host.emitState(host.state.copyWith(templates: page.data));
      }),
    ]);
    if (!host.current(scope, generation, revision)) return;
    final eligibility = values[1] as TemplateEligibility;
    if (eligibility.workspaceId != scope.workspaceId ||
        eligibility.authorizedOccurrences.any(
          (v) => v.template.workspaceId != scope.workspaceId,
        )) {
      throw const FormatException('Cross-scope attendance');
    }
    host.emitState(
      FlexibleAttendanceState(
        loading: false,
        failure: host.state.failure,
        offlinePending: host.state.offlinePending,
        offlineRejected: host.state.offlineRejected,
        recovery: host.state.recovery,
        legacyReviews: host.state.legacyReviews,
        recoveryBlocked: host.state.recoveryBlocked,
        current: host.state.current,
        eligibility: eligibility,
        templates: host.state.templates,
      ),
    );
  } catch (error) {
    if (host.current(scope, generation, revision)) {
      host.emitState(
        host.state.copyWith(
          loading: false,
          refreshing: false,
          recoveryBlocked: true,
          failure: fixedShiftFailure(
            error,
            'Unable to load attendance. Restore access and refresh; saved operations are retained.',
          ),
        ),
      );
    }
  }
}

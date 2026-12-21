import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/session/feature_scope.dart';
import 'package:shiftly/features/fixed_shifts/domain/repositories/offline_capable_fixed_shift_repository.dart';
import 'package:shiftly/features/fixed_shifts/domain/repositories/offline_punch_store.dart';
import 'package:shiftly/features/fixed_shifts/domain/services/offline_punch_sync_service.dart';
import 'package:shiftly/features/fixed_shifts/presentation/cubit/fixed_shift_cubit_helpers.dart';
import 'package:shiftly/features/fixed_shifts/presentation/cubit/flexible_attendance_host.dart';

Future<void> loadOfflineAttendance(
  FlexibleAttendanceHost host,
  FeatureSessionScope scope,
  int generation,
  int revision,
) async {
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
        pendingClockOutIds: matching
            .where((item) => !item.rejected && item.kind == 'clock_out')
            .map((item) => item.attendanceId)
            .whereType<String>()
            .toSet(),
        offlinePending: matching.where((item) => !item.rejected).length,
        offlineRejected: matching.where((item) => item.rejected).length,
      ),
    );
  }
}

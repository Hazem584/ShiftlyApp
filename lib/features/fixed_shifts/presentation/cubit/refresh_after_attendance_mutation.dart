import 'dart:async';

import 'package:shiftly/core/error/failure.dart';
import 'package:shiftly/core/session/feature_scope.dart';
import 'package:shiftly/features/fixed_shifts/presentation/cubit/flexible_attendance_host.dart';

Future<void> refreshAfterAttendanceMutation(
  FlexibleAttendanceHost host,
  FeatureSessionScope scope,
  int generation,
  int revision,
  FutureOr<void> Function()? onAttendanceChanged,
) async {
  try {
    await onAttendanceChanged?.call();
  } catch (_) {}
  if (!host.current(scope, generation, revision)) return;
  try {
    final eligibility = await host.repository.getEligibility(scope.workspaceId);
    if (!host.current(scope, generation, revision)) return;
    if (eligibility.workspaceId != scope.workspaceId) {
      throw const FormatException('Cross-scope eligibility');
    }
    host.emitState(
      host.state.copyWith(
        eligibility: eligibility,
        recoveryBlocked:
            host.state.recovery != null || host.state.legacyReviewRequired,
      ),
    );
  } catch (_) {
    if (host.current(scope, generation, revision)) {
      host.emitState(
        host.state.copyWith(
          recoveryBlocked: true,
          failure: const Failure(
            message: 'Attendance saved. Schedule refresh failed; retry refresh before another clock-in.',
          ),
        ),
      );
    }
  }
}

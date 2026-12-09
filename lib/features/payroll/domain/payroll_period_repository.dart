import 'package:shiftly/features/payroll/domain/payroll_period_lock.dart';

abstract interface class PayrollPeriodRepository {
  Future<List<PayrollPeriodLock>> listLocks(String workspaceId);

  Future<PayrollPeriodLock> lockPeriod(
    String workspaceId, {
    required int year,
    required int month,
    String? note,
  });

  Future<void> unlockPeriod(
    String workspaceId, {
    required int year,
    required int month,
  });
}

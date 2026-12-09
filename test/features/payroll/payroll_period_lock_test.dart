import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/features/payroll/domain/payroll_period_lock.dart';

void main() {
  test('PayrollPeriodLock parses JSON payload cleanly', () {
    final lock = PayrollPeriodLock.fromJson({
      'year': 2026,
      'month': 12,
      'lockedAt': '2026-12-09T09:00:00Z',
      'lockedByName': 'Hazem',
      'notifiedCount': 14,
      'note': 'December payroll',
    });
    expect(lock.key, '2026-12');
    expect(lock.notifiedCount, 14);
    expect(lock.lockedByName, 'Hazem');
  });
}

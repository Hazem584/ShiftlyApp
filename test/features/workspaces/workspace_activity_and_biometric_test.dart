import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shiftly/core/security/biometric_lock_service.dart';
import 'package:shiftly/features/workspaces/domain/entities/workspace_activity_log.dart';

void main() {
  test('WorkspaceActivityLog parses JSON payload cleanly', () {
    final log = WorkspaceActivityLog.fromJson({
      'id': 'log-1',
      'action': 'PAYROLL_ENTRY_CREATED',
      'entityType': 'PAYROLL',
      'summary': 'BONUS: 500 EGP for Adel',
      'actorName': 'Hazem',
      'actorEmail': 'hazem@example.com',
      'createdAt': '2026-12-06T20:00:00Z',
    });
    expect(log.id, 'log-1');
    expect(log.entityType, 'PAYROLL');
    expect(log.actorName, 'Hazem');
    expect(log.summary, 'BONUS: 500 EGP for Adel');
  });

  test('BiometricLockService persists enabled preference', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final service = BiometricLockService(prefs);
    expect(service.isEnabled(), isFalse);
    await service.setEnabled(true);
    expect(service.isEnabled(), isTrue);
    await service.setEnabled(false);
    expect(service.isEnabled(), isFalse);
  });
}

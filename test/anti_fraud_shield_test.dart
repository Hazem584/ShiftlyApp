import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/models/employee.dart';
import 'package:shiftly/core/models/workspace_attendance_policies.dart';
import 'package:shiftly/features/employees/data/workforce_entity_mapper.dart';
import 'package:shiftly/features/employees/presentation/widgets/employee_trusted_device_card.dart';
import 'package:shiftly/features/fixed_shifts/presentation/selfie/selfie_liveness_helper.dart';

void main() {
  group('verifyLivenessFrames', () {
    test('rejects empty or identical frames', () {
      final frame = Uint8List.fromList(List<int>.generate(512, (i) => i % 255));
      expect(verifyLivenessFrames(Uint8List(0), frame), isFalse);
      expect(verifyLivenessFrames(frame, Uint8List.fromList(frame)), isFalse);
    });

    test('accepts distinct live frames', () {
      final first = Uint8List.fromList(List<int>.generate(512, (i) => i % 255));
      final second = Uint8List.fromList(
        List<int>.generate(512, (i) => (i + 37) % 255),
      );
      expect(verifyLivenessFrames(first, second), isTrue);
    });
  });

  test('parses trusted device metadata on employee', () {
    final employee = parseEmployee({
      'id': 'm-1',
      'profileId': 'p-1',
      'role': 'EMPLOYEE',
      'status': 'ACTIVE',
      'hasTrustedDevice': true,
      'trustedDeviceName': 'Pixel 9',
      'trustedDeviceBoundAt': '2027-01-01T08:00:00.000Z',
      'createdAt': '2027-01-01T08:00:00.000Z',
      'updatedAt': '2027-01-01T08:00:00.000Z',
    });
    expect(employee.hasTrustedDevice, isTrue);
    expect(employee.trustedDeviceName, 'Pixel 9');
    expect(employee.trustedDeviceBoundAt, isNotNull);
  });

  test('copies workspace attendance policies', () {
    const base = WorkspaceAttendancePolicies();
    final updated = base.copyWith(
      deviceBindingEnabled: true,
      selfieLivenessRequired: true,
    );
    expect(updated.deviceBindingEnabled, isTrue);
    expect(updated.selfieLivenessRequired, isTrue);
  });

  testWidgets('EmployeeTrustedDeviceCard confirms and triggers reset', (
    tester,
  ) async {
    await initializeDateFormatting('en');
    var resetCalled = false;
    final employee = Employee(
      id: 'm-1',
      fullName: 'Ahmed',
      phone: null,
      email: 'ahmed@example.com',
      jobTitle: 'Picker',
      location: null,
      shift: null,
      startDate: null,
      employmentStatus: EmploymentStatus.active,
      hasTrustedDevice: true,
      trustedDeviceName: 'Galaxy S24',
      trustedDeviceBoundAt: DateTime.utc(2027, 1, 1, 8),
    );
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [AppLocalizations.delegate],
        home: Scaffold(
          body: EmployeeTrustedDeviceCard(
            employee: employee,
            workspaceId: 'w-1',
            membershipId: 'm-1',
            onResetConfirmed: () async => resetCalled = true,
          ),
        ),
      ),
    );
    expect(find.textContaining('Galaxy S24'), findsOneWidget);
    await tester.tap(find.byKey(const Key('reset-trusted-device')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm-reset-trusted-device')));
    await tester.pumpAndSettle();
    expect(resetCalled, isTrue);
  });
}

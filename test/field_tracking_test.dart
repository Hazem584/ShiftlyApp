import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/models/employee.dart';
import 'package:shiftly/features/employees/presentation/widgets/employee_field_tracking_card.dart';
import 'package:shiftly/features/field_tracking/domain/repositories/field_tracking_repository.dart';

void main() {
  test('parses LiveFieldEmployee JSON payload with visits', () {
    final employee = LiveFieldEmployee.fromJson({
      'attendanceId': 'a-1',
      'membershipId': 'm-1',
      'fullName': 'Hassan',
      'clockInAt': '2027-01-02T08:00:00.000Z',
      'latestLatitude': 30.05,
      'latestLongitude': 31.23,
      'visitCount': 1,
      'points': [
        {
          'id': 'p-1',
          'attendanceId': 'a-1',
          'employeeMembershipId': 'm-1',
          'kind': 'VISIT',
          'latitude': 30.05,
          'longitude': 31.23,
          'clientName': 'Cairo Hub',
          'recordedAt': '2027-01-02T09:00:00.000Z',
        },
      ],
      'visits': [
        {
          'id': 'p-1',
          'attendanceId': 'a-1',
          'employeeMembershipId': 'm-1',
          'kind': 'VISIT',
          'latitude': 30.05,
          'longitude': 31.23,
          'clientName': 'Cairo Hub',
          'recordedAt': '2027-01-02T09:00:00.000Z',
        },
      ],
    });
    expect(employee.fullName, 'Hassan');
    expect(employee.visitCount, 1);
    expect(employee.visits.single.isVisit, isTrue);
    expect(employee.visits.single.clientName, 'Cairo Hub');
  });

  testWidgets('EmployeeFieldTrackingCard toggles field tracking flag', (
    tester,
  ) async {
    bool? savedValue;
    const employee = Employee(
      id: 'm-1',
      fullName: 'Hassan',
      phone: null,
      email: 'hassan@example.com',
      jobTitle: 'Driver',
      location: null,
      shift: null,
      startDate: null,
      employmentStatus: EmploymentStatus.active,
      fieldTrackingEnabled: false,
    );
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [AppLocalizations.delegate],
        home: Scaffold(
          body: EmployeeFieldTrackingCard(
            employee: employee,
            workspaceId: 'w-1',
            membershipId: 'm-1',
            onChanged: (value) async => savedValue = value,
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('employee-field-tracking-toggle')));
    await tester.pump();
    expect(savedValue, isTrue);
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/features/attendance/domain/entities/attendance_record_api.dart';
import 'package:shiftly/features/attendance/presentation/widgets/manager_attendance_record_info.dart';
import 'package:shiftly/features/employee_experience/presentation/employee_record_tile.dart';

const _operationalTimestamp = '2026-11-29T00:00:00.000Z';
const _assignmentId = 'test-assignment-id';
const _timezone = 'Africa/Cairo';

AttendanceRecordApi _record() => AttendanceRecordApi.fromJson({
  'id': 'attendance-1',
  'workspaceId': 'workspace-1',
  'employeeMembershipId': 'employee-1',
  'source': 'TEMPLATE',
  'templateName': 'Morning',
  'operationalDate': _operationalTimestamp,
  'occurrenceKind': 'BASELINE',
  'assignmentId': _assignmentId,
  'clockInAt': '2026-11-29T06:39:00Z',
  'clockOutAt': '2026-11-29T15:53:00Z',
  'reviewStatus': 'APPROVED',
  'minutesLate': 0,
  'workedMinutes': 554,
  'createdAt': '2026-11-29T06:39:00Z',
  'updatedAt': '2026-11-29T15:53:00Z',
  'employee': {
    'id': 'employee-1',
    'profileId': 'profile-1',
    'role': 'EMPLOYEE',
    'status': 'ACTIVE',
    'fullName': 'Adel Emam',
  },
});

void main() {
  testWidgets('employee history shows the operational day and separate times', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EmployeeRecordTile(record: _record(), timezone: _timezone),
        ),
      ),
    );
    expect(find.text('Sun, Nov 29, 2026'), findsOneWidget);
    expect(find.text('Morning'), findsOneWidget);
    expect(find.text('8:39 AM–5:53 PM'), findsOneWidget);
    expect(find.textContaining(_operationalTimestamp), findsNothing);
  });

  testWidgets('manager records show the day and the assigned employee name', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => ListView(
              children: buildManagerAttendanceRecordInfo(
                context,
                _record(),
                _timezone,
              ),
            ),
          ),
        ),
      ),
    );
    expect(find.text('Template: Morning • 2026-11-29'), findsOneWidget);
    expect(find.text('Assigned to: Adel Emam'), findsOneWidget);
    expect(find.textContaining(_assignmentId), findsNothing);
    expect(find.textContaining(_operationalTimestamp), findsNothing);
  });
}

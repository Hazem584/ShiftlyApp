import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/features/attendance/domain/repositories/attendance_calendar_repository.dart';
import 'package:shiftly/features/auth/domain/entities/current_user.dart';
import 'package:shiftly/features/shifts/domain/repositories/shift_repository.dart';
import 'package:shiftly/features/team_work/domain/attendance_overtime_preview.dart';
import 'package:shiftly/features/team_work/domain/team_work_repository.dart';
import 'package:shiftly/features/team_work/presentation/dialogs/edit_attendance_day_dialog.dart';

class DayRepository implements TeamWorkRepository {
  int requests = 0, direct = 0;
  int? overtime;
  String? employee, assignment, date, submittedReason;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
  @override
  Future<void> requestMissedAttendance(
    String workspaceId, {
    String? assignmentId,
    String? extraAuthorizationId,
    String? shiftId,
    required String operationalDate,
    required String reasonKind,
    required DateTime clockIn,
    required DateTime clockOut,
    required String reason,
  }) async {
    requests++;
    submittedReason = reason;
    assignment = assignmentId;
    date = operationalDate;
  }

  @override
  Future<void> recordAttendanceDay(
    String workspaceId, {
    required String employeeMembershipId,
    int? overtimeOverrideMinutes,
    String? attendanceId,
    String? assignmentId,
    String? extraAuthorizationId,
    String? shiftId,
    required String operationalDate,
    required String reasonKind,
    required DateTime clockIn,
    required DateTime clockOut,
    required String reason,
  }) async {
    direct++;
    overtime = overtimeOverrideMinutes;
    submittedReason = reason;
    employee = employeeMembershipId;
    assignment = assignmentId;
    date = operationalDate;
  }
}

void main() {
  final start = DateTime.utc(2026, 10, 1, 8),
      end = DateTime.utc(2026, 10, 1, 16);
  final employee = ShiftEmployeeSummary(
    membershipId: 'employee',
    profileId: 'profile',
    role: WorkspaceRole.employee,
    membershipStatus: MembershipStatus.active,
    fullName: 'Employee',
  );
  final shift = ShiftRecord(
    id: 'schedule:assignment:2026-10-01',
    workspaceId: 'workspace',
    employeeMembershipId: 'employee',
    createdByMembershipId: 'manager',
    assignmentId: 'assignment',
    startsAt: start,
    endsAt: end,
    breakMinutes: 60,
    graceMinutes: 0,
    status: ShiftStatus.scheduled,
    createdAt: start,
    updatedAt: start,
    employee: employee,
  );
  test(
    'a full missed shift shows planned unused break and after-shift work',
    () {
      final preview = previewAttendanceOvertime(
        AttendanceCalendarEntry(
          employeeMembershipId: 'employee',
          employee: employee,
          status: CalendarAttendanceStatus.absent,
          shift: shift,
        ),
        start,
        end.add(const Duration(minutes: 30)),
      );
      expect(preview.unusedBreak, 60);
      expect(preview.afterShift, 30);
    },
  );
  for (final manager in [false, true]) {
    testWidgets(
      manager
          ? 'manager day edit saves directly'
          : 'employee day edit submits for approval',
      (tester) async {
        final repository = DayRepository();
        await tester.pumpWidget(
          MaterialApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: TextButton(
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (_) => EditAttendanceDayDialog(
                      entry: AttendanceCalendarEntry(
                        employeeMembershipId: 'employee',
                        employee: employee,
                        status: CalendarAttendanceStatus.absent,
                        shift: shift,
                      ),
                      date: DateTime(2026, 10, 1),
                      workspaceId: 'workspace',
                      timezone: 'Etc/UTC',
                      manager: manager,
                      repository: repository,
                    ),
                  ),
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();
        const employeeReason = 'I attended this shift but forgot to clock in.';
        final reasonField = find.byType(TextFormField);
        if (manager) {
          final total = find.byKey(const Key('attendance-overtime-total'));
          expect(total, findsOneWidget);
          await tester.enterText(total, '45');
        } else {
          expect(reasonField, findsOneWidget);
          await tester.enterText(reasonField, employeeReason);
        }
        await tester.ensureVisible(
          find.byKey(const Key('save-attendance-day')),
        );
        await tester.tap(find.byKey(const Key('save-attendance-day')));
        await tester.pumpAndSettle();
        expect(repository.direct, manager ? 1 : 0);
        expect(repository.overtime, manager ? 45 : null);
        expect(repository.requests, manager ? 0 : 1);
        expect(repository.assignment, 'assignment');
        expect(repository.date, '2026-10-01');
        expect(
          repository.submittedReason,
          manager ? 'Updated by manager' : employeeReason,
        );
        if (manager) expect(repository.employee, 'employee');
        expect(tester.takeException(), isNull);
      },
    );
  }
}

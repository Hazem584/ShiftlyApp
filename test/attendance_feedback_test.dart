import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/core/error/failure.dart';
import 'package:shiftly/features/breaks/domain/shift_break_state.dart';
import 'package:shiftly/features/employee_experience/presentation/employee_active_attendance_screen.dart';
import 'package:shiftly/features/employee_experience/presentation/employee_attendance_gate.dart';
import 'package:shiftly/features/fixed_shifts/domain/repositories/fixed_shift_repository.dart';
import 'package:shiftly/features/fixed_shifts/presentation/cubit/fixed_shifts_cubit.dart';

import 'support/attendance_test_cubit.dart';

final _date = DateTime.utc(2026, 11, 1, 10, 10, 38);
FlexibleAttendance _attendance({ShiftBreakState? breaks}) => FlexibleAttendance(
  id: 'attendance',
  workspaceId: 'workspace',
  employeeMembershipId: 'employee',
  source: AttendanceSource.template,
  templateName: 'Morning operations',
  clockInAt: _date.subtract(const Duration(hours: 4, minutes: 12, seconds: 38)),
  scheduledStartAt: DateTime.utc(2026, 11, 1, 6),
  scheduledEndAt: DateTime.utc(2026, 11, 1, 14),
  operationalDate: '2026-11-01',
  classification: AttendanceClassification.onTime,
  minutesLate: 0,
  createdAt: _date,
  updatedAt: _date,
  breakState: breaks,
);
EligibleShiftOccurrence _entry({bool eligible = true}) =>
    EligibleShiftOccurrence(
      occurrenceKind: 'BASELINE',
      assignmentId: 'assignment',
      timezone: 'Africa/Cairo',
      eligible: eligible,
      template: ShiftTemplate(
        id: 'template',
        workspaceId: 'workspace',
        name: 'Morning operations',
        color: '#4338CA',
        startMinute: 480,
        endMinute: 960,
        graceMinutes: 10,
        allowedEarlyCheckInMinutes: 15,
        allowedLateCheckInMinutes: 60,
        minimumWorkMinutes: 240,
        active: true,
        overnight: false,
        createdAt: _date,
        updatedAt: _date,
      ),
      operationalDate: '2026-11-01',
      scheduledStartAt: DateTime.utc(2026, 11, 1, 6),
      scheduledEndAt: DateTime.utc(2026, 11, 1, 14),
      checkInWindowStart: DateTime.utc(2026, 11, 1, 5, 45),
      checkInWindowEnd: DateTime.utc(2026, 11, 1, 7),
      classification: AttendanceClassification.onTime,
      lateMinutes: 0,
      recommended: true,
    );
FlexibleAttendanceState _state(EligibleShiftOccurrence e, {Failure? failure}) =>
    FlexibleAttendanceState(
      loading: false,
      failure: failure,
      eligibility: TemplateEligibility(
        workspaceId: 'workspace',
        timezone: 'Africa/Cairo',
        evaluatedAt: DateTime.utc(2026, 11, 1, 6),
        recommended: e,
        eligibleTemplates: [e],
        authorizedOccurrences: [e],
      ),
    );

class _QueuedCubit extends AttendanceTestCubit {
  _QueuedCubit(super.initial);
  int submissions = 0;
  @override
  Future<FixedShiftMutationResult> clockIn(
    EligibleShiftOccurrence entry,
  ) async {
    submissions++;
    return FixedShiftMutationResult.queued;
  }
}

void main() {
  for (final stale in [false, true]) {
    testWidgets(
      'Home check-in confirms and rechecks eligibility stale=$stale',
      (tester) async {
        final state = _state(_entry());
        final cubit = _QueuedCubit(state);
        addTearDown(cubit.close);
        await tester.pumpWidget(
          BlocProvider<FlexibleAttendanceCubit>.value(
            value: cubit,
            child: MaterialApp(
              home: Scaffold(
                body: EmployeeAttendanceGate(
                  state: state,
                  timezone: 'Africa/Cairo',
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.byKey(const Key('home-check-in')));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const Key('confirm-flexible-clock-in')),
          findsNothing,
        );
        expect(cubit.submissions, 0);
        await tester.drag(
          find.byKey(const Key('home-check-in')),
          const Offset(650, 0),
        );
        await tester.pumpAndSettle();
        expect(cubit.submissions, 0);
        if (stale) cubit.emitState(state.copyWith(recoveryBlocked: true));
        await tester.tap(find.byKey(const Key('confirm-flexible-clock-in')));
        await tester.pumpAndSettle();
        expect(cubit.submissions, stale ? 0 : 1);
        expect(
          find.text('Attendance saved offline'),
          stale ? findsNothing : findsOneWidget,
        );
        expect(find.text('Check-in blocked'), findsNothing);
      },
    );
  }
  testWidgets(
    'Only a queued checkout for this attendance replaces live controls',
    (tester) async {
      final initial = FlexibleAttendanceState(
        loading: false,
        current: _attendance(),
        offlinePending: 1,
        pendingClockOutIds: const {'other'},
      );
      final cubit = _QueuedCubit(initial);
      addTearDown(cubit.close);
      await tester.pumpWidget(
        BlocProvider<FlexibleAttendanceCubit>.value(
          value: cubit,
          child: const MaterialApp(
            home: EmployeeActiveAttendanceScreen(timezone: 'Africa/Cairo'),
          ),
        ),
      );
      expect(find.byKey(const Key('employee-check-out')), findsOneWidget);
      cubit.emitState(
        initial.copyWith(pendingClockOutIds: const {'attendance'}),
      );
      await tester.pumpAndSettle();
      expect(find.text('Check-out saved offline'), findsOneWidget);
      expect(find.byKey(const Key('employee-check-out')), findsNothing);
      await tester.tap(find.text('Refresh'));
      await tester.pumpAndSettle();
      expect(cubit.refreshes, 1);
    },
  );
}

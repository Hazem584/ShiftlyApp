import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/core/widgets/motion_entry.dart';
import 'package:shiftly/core/widgets/success_mark.dart';
import 'package:shiftly/features/dashboard/presentation/widgets/employee_dashboard_attendance_section.dart';
import 'package:shiftly/features/employee_experience/presentation/employee_break_timer.dart';
import 'package:shiftly/features/fixed_shifts/domain/repositories/fixed_shift_repository.dart';
import 'package:shiftly/features/fixed_shifts/presentation/cubit/fixed_shifts_cubit.dart';

import 'support/attendance_test_cubit.dart';

void main() {
  final start = DateTime.utc(2026, 11, 1, 6);
  FlexibleAttendanceState shift({bool closed = false}) =>
      FlexibleAttendanceState(
        loading: false,
        current: FlexibleAttendance(
          id: 'morning',
          workspaceId: 'workspace',
          employeeMembershipId: 'employee',
          source: AttendanceSource.template,
          classification: AttendanceClassification.onTime,
          clockInAt: start,
          clockOutAt: closed ? start.add(const Duration(hours: 9)) : null,
          minutesLate: 0,
          workedMinutes: closed ? 540 : null,
          netWorkedMinutes: closed ? 510 : null,
          overtimeMinutes: closed ? 30 : 0,
          createdAt: start,
          updatedAt: start,
        ),
      );

  testWidgets(
    'Home shares the shift card and only shows completion after checkout',
    (tester) async {
      final cubit = AttendanceTestCubit(shift());
      addTearDown(cubit.close);
      await tester.binding.setSurfaceSize(const Size(360, 740));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        BlocProvider<FlexibleAttendanceCubit>.value(
          value: cubit,
          child: MaterialApp(
            home: Scaffold(
              body: ListView(
                children: const [
                  EmployeeDashboardAttendanceSection(timezone: 'Africa/Cairo'),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(SuccessMark), findsNothing);
      await tester.tap(find.byKey(const Key('view-active-attendance')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 120));
      expect(tester.takeException(), isNull);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('employee-check-out')), findsOneWidget);
      cubit.emitState(shift().copyWith(clockingOut: true));
      await tester.pump();
      expect(find.byType(SuccessMark), findsNothing);
      cubit.emitState(shift(closed: true));
      await tester.pumpAndSettle();
      expect(find.byType(SuccessMark), findsOneWidget);
      expect(find.text('8 h 30 min · 30 min overtime'), findsOneWidget);
      expect(find.text('Pending review'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('reduced motion shows the final ring and title immediately', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: Scaffold(
            body: MotionEntry(
              child: EmployeeBreakTimer(
                remaining: .25,
                accent: Colors.orange,
                time: '04:00',
                low: true,
                duration: '4 min',
              ),
            ),
          ),
        ),
      ),
    );
    expect(find.text('04:00'), findsOneWidget);
    expect(
      tester
          .widget<CircularProgressIndicator>(
            find.byType(CircularProgressIndicator),
          )
          .value,
      .25,
    );
    expect(
      find.descendant(
        of: find.byType(MotionEntry),
        matching: find.byType(Opacity),
      ),
      findsNothing,
    );
  });
}

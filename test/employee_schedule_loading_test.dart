import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/core/widgets/app_content_loading.dart';
import 'package:shiftly/core/widgets/refresh_progress_bar.dart';
import 'package:shiftly/features/attendance/presentation/cubit/attendance_calendar_cubit.dart';
import 'package:shiftly/features/employee_experience/presentation/employee_schedule_content.dart';
import 'package:shiftly/features/employee_experience/presentation/employee_schedule_status.dart';
import 'package:shiftly/features/fixed_shifts/presentation/cubit/fixed_shifts_cubit.dart';

void main() {
  testWidgets(
    'employeeScheduleStatus hides shimmer when hasContent is true during load',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => Column(
                children: employeeScheduleStatus(
                  context,
                  const AttendanceCalendarState(loading: true),
                  onRetry: () {},
                  hasContent: true,
                ),
              ),
            ),
          ),
        ),
      );

      expect(find.byType(AppContentLoading), findsNothing);
      final bar = tester.widget<RefreshProgressBar>(
        find.byType(RefreshProgressBar),
      );
      expect(bar.visible, isTrue);
    },
  );

  testWidgets(
    'EmployeeScheduleContent hides attendance gate while attendance loads',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: EmployeeScheduleContent(
              calendar: const AttendanceCalendarState(loading: true),
              state: const FlexibleAttendanceState(loading: true),
              timezone: 'Africa/Cairo',
              week: 0,
              onMove: (_) async {},
              onRetry: () {},
            ),
          ),
        ),
      );

      expect(find.text('Checking your attendance'), findsNothing);
      expect(find.byType(AppContentLoading), findsOneWidget);
    },
  );
}

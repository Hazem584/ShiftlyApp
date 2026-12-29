import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/models/employee.dart';
import 'package:shiftly/core/theme/app_theme.dart';
import 'package:shiftly/core/widgets/animated_number_text.dart';
import 'package:shiftly/features/dashboard/domain/entities/manager_dashboard_summary.dart';
import 'package:shiftly/features/employees/presentation/widgets/employee_details_header.dart';
import 'package:shiftly/features/employees/presentation/widgets/employee_list_employee_card.dart';
import 'package:shiftly/features/manager_experience/presentation/manager_attendance_overview.dart';
import 'package:shiftly/features/team_work/presentation/widgets/manager_tasks_filter_bar.dart';

Widget _host(Widget child) => MaterialApp(
  theme: AppTheme.lightTheme(),
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: const [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  home: Scaffold(body: Center(child: child)),
);

void main() {
  testWidgets('ManagerAttendanceOverview animates KPI counts cleanly', (
    tester,
  ) async {
    const summary = ManagerDashboardSummary(
      totalEmployees: 20,
      scheduledToday: 16,
      clockedInNow: 12,
      completedToday: 0,
      lateToday: 2,
      missedToday: 1,
      onApprovedLeave: 3,
      pendingLeaveRequests: 0,
      unreadNotifications: 0,
    );
    await tester.pumpWidget(
      _host(const ManagerAttendanceOverview(summary: summary)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 90));
    double progress() => tester
        .widget<LinearProgressIndicator>(
          find.byType(LinearProgressIndicator).first,
        )
        .value!;
    expect(progress(), inExclusiveRange(0, 10 / 16));
    await tester.pumpAndSettle();
    expect(progress(), closeTo(10 / 16, 0.0001));

    expect(find.byType(AnimatedNumberText), findsNWidgets(4));
    expect(find.text('12'), findsOneWidget);
    expect(find.text('2 late'), findsOneWidget);
    expect(find.text('1 absent'), findsOneWidget);
    expect(find.text('3 on leave'), findsOneWidget);
  });

  testWidgets('ManagerTasksFilterBar smoothly swaps badge text', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        ManagerTasksFilterBar(
          totalCount: 3,
          urgentCount: 1,
          correctionCount: 1,
          leaveCount: 1,
          lateCount: 0,
          selected: 'ALL',
          onSelected: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('3 pending'), findsOneWidget);

    await tester.pumpWidget(
      _host(
        ManagerTasksFilterBar(
          totalCount: 0,
          urgentCount: 0,
          correctionCount: 0,
          leaveCount: 0,
          lateCount: 0,
          selected: 'ALL',
          onSelected: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('All caught up'), findsOneWidget);
  });

  testWidgets('team card and details header share matching Hero avatar tag', (
    tester,
  ) async {
    const employee = Employee(
      id: 'emp-42',
      fullName: 'Adel Emam',
      phone: null,
      email: 'adel@shiftly.app',
      jobTitle: 'Associate',
      location: null,
      shift: null,
      startDate: null,
      employmentStatus: EmploymentStatus.active,
      attendanceStatus: AttendanceStatus.present,
    );
    await tester.pumpWidget(
      _host(
        const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            EmployeeListEmployeeCard(employee: employee),
            EmployeeDetailsHeader(employee: employee),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    final heroes = tester.widgetList<Hero>(find.byType(Hero)).toList();
    expect(heroes.length, 2);
    expect(heroes[0].tag, 'employee-avatar-emp-42');
    expect(heroes[1].tag, 'employee-avatar-emp-42');
  });
}

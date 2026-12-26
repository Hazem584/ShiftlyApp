import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/theme/app_theme.dart';
import 'package:shiftly/features/attendance/domain/entities/shift_models.dart';
import 'package:shiftly/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:shiftly/features/auth/domain/entities/current_user.dart';
import 'package:shiftly/features/breaks/domain/shift_break_state.dart';
import 'package:shiftly/features/dashboard/domain/entities/dashboard_data.dart';
import 'package:shiftly/features/dashboard/domain/entities/employee_dashboard_identity.dart';
import 'package:shiftly/features/dashboard/domain/entities/employee_dashboard_summary.dart';
import 'package:shiftly/features/dashboard/domain/entities/manager_dashboard_summary.dart';
import 'package:shiftly/features/employee_experience/presentation/employee_quick_actions.dart';
import 'package:shiftly/features/employee_experience/presentation/employee_record_timeline.dart';
import 'package:shiftly/features/employee_experience/presentation/employee_schedule_day_strip.dart';
import 'package:shiftly/features/manager_experience/presentation/manager_attendance_overview.dart';

Widget _wrap(Widget child, {Locale locale = const Locale('en')}) => MaterialApp(
  locale: locale,
  theme: AppTheme.lightTheme(),
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: const [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

void main() {
  testWidgets('EmployeeQuickActions renders 4 actions in Arabic RTL at 360px', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    const summary = EmployeeDashboardSummary(
      pendingLeaveRequests: 0,
      approvedLeaveRequests: 0,
      unreadNotifications: 0,
    );
    final dashboard = EmployeeDashboardData(
      date: '2026-12-26',
      timezone: 'Africa/Cairo',
      employee: const EmployeeDashboardIdentity(
        membershipId: 'm1',
        fullName: 'Adel',
      ),
      recentLeaveRequests: const [],
      summary: summary,
      generatedAt: DateTime(2026, 12, 26),
    );
    await tester.pumpWidget(
      _wrap(
        EmployeeQuickActions(summary: summary, dashboard: dashboard),
        locale: const Locale('ar'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('employee-quick-actions')), findsOneWidget);
    expect(find.text('مرتبي'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('EmployeeScheduleDayStrip renders 7 days with active dots', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        EmployeeScheduleDayStrip(
          firstDay: 15,
          lastDay: 21,
          month: DateTime(2026, 12),
          timezone: 'Africa/Cairo',
          activeDays: const {15, 17, 20},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('employee-schedule-day-strip')),
      findsOneWidget,
    );
    expect(find.text('15'), findsOneWidget);
    expect(find.text('21'), findsOneWidget);
  });

  testWidgets('EmployeeRecordTimeline shows in, break, scheduled end, out', (
    tester,
  ) async {
    final record = AttendanceRecordApi(
      id: 'att-1',
      workspaceId: 'ws-1',
      shiftId: null,
      employeeMembershipId: 'emp-1',
      clockInAt: DateTime.utc(2026, 12, 20, 6),
      clockOutAt: DateTime.utc(2026, 12, 20, 15),
      scheduledEndAt: DateTime.utc(2026, 12, 20, 14),
      reviewStatus: AttendanceReviewStatus.approved,
      minutesLate: 0,
      breakState: const ShiftBreakState(
        allowedMinutes: 30,
        consumedSeconds: 1500,
      ),
      createdAt: DateTime.utc(2026, 12, 20, 6),
      updatedAt: DateTime.utc(2026, 12, 20, 15),
      employee: const ShiftEmployeeSummary(
        membershipId: 'emp-1',
        profileId: 'prof-1',
        role: WorkspaceRole.employee,
        membershipStatus: MembershipStatus.active,
      ),
    );
    await tester.pumpWidget(
      _wrap(EmployeeRecordTimeline(record: record, zone: 'Africa/Cairo')),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('employee-record-timeline')), findsOneWidget);
    expect(find.text('Break'), findsOneWidget);
    expect(find.text('Scheduled end'), findsOneWidget);
  });

  testWidgets('ManagerAttendanceOverview exposes interactive KPI keys', (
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
      _wrap(const ManagerAttendanceOverview(summary: summary)),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('kpi-on-shift')), findsOneWidget);
    expect(find.byKey(const Key('kpi-late')), findsOneWidget);
    expect(find.byKey(const Key('kpi-absent')), findsOneWidget);
    expect(find.byKey(const Key('kpi-on-leave')), findsOneWidget);
  });
}

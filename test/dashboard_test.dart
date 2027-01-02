import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/app.dart';
import 'package:shiftly/core/error/api_exception.dart';
import 'package:shiftly/core/session/feature_scope.dart';
import 'package:shiftly/features/auth/domain/entities/current_user.dart';
import 'package:shiftly/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:shiftly/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:shiftly/features/dashboard/presentation/screens/employee_dashboard_screen.dart';
import 'package:shiftly/features/employees/data/mock_employee_repository.dart';
import 'package:shiftly/features/fixed_shifts/presentation/cubit/fixed_shifts_cubit.dart';
import 'package:shiftly/features/manager_experience/presentation/manager_attendance_overview.dart';
import 'package:shiftly/features/notifications/data/mock_notification_repository.dart';
import 'package:shiftly/features/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:shiftly/features/tasks/application/tasks_cubit.dart';
import 'package:shiftly/features/tasks/data/memory_task_repository.dart';
import 'package:shiftly/features/tasks/domain/task_reminders.dart';

import 'dashboard_fixtures.dart';
import 'support/attendance_test_cubit.dart';

class _DashboardFake implements DashboardRepository {
  _DashboardFake({ManagerDashboardData? manager})
    : manager = manager ?? dashboardManagerForPreview();

  ManagerDashboardData manager;
  EmployeeDashboardData employee = employeeDashboard(timezone: 'Etc/UTC');
  Object? error;
  int calls = 0;
  Completer<ManagerDashboardData>? pending;

  @override
  Future<ManagerDashboardData> getManagerDashboard(String workspaceId) async {
    calls += 1;
    if (pending != null) return pending!.future;
    if (error != null) throw error!;
    return manager;
  }

  @override
  Future<EmployeeDashboardData> getEmployeeDashboard(String workspaceId) async {
    if (error != null) throw error!;
    return employee;
  }

  @override
  Future<LaborRadarData?> getLaborRadar(String workspaceId) async => null;

  @override
  Future<List<AnomalyRadarItem>> getAnomalyRadar(String workspaceId) async =>
      const [];

  @override
  Future<CopilotReply> askCopilot(
    String workspaceId,
    String question, {
    String locale = 'en',
    List<({bool user, String text})> history = const [],
  }) async => const CopilotReply(answer: '', intent: 'SUMMARY');
}

ManagerDashboardData dashboardManagerForPreview({
  int totalEmployees = 12,
  int clockedInNow = 2,
  int scheduledToday = 4,
  int lateToday = 1,
  int missedToday = 0,
  int onApprovedLeave = 1,
}) => ManagerDashboardData.fromJson(
  managerDashboardJson(
    timezone: 'Etc/UTC',
    totalEmployees: totalEmployees,
    clockedInNow: clockedInNow,
    scheduledToday: scheduledToday,
    lateToday: lateToday,
    missedToday: missedToday,
    onApprovedLeave: onApprovedLeave,
  ),
);

void main() {
  testWidgets('renders real metrics, header integrations, and no fake trends', (
    tester,
  ) async {
    final repository = _DashboardFake();
    await tester.pumpWidget(_app(repository));
    await tester.pumpAndSettle();
    expect(find.text('TODAY’S ATTENDANCE'), findsOneWidget);
    expect(find.text('of 4 on shift'), findsOneWidget);
    expect(find.text('Needs your review'), findsOneWidget);
    expect(find.text('1 late'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('1 on leave'), findsOneWidget);
    final attendance = find.byType(ManagerAttendanceOverview);
    for (final (label, rate) in [
      ('On-time rate', '50%'),
      ('Late rate', '25%'),
      ('Absence rate', '0%'),
    ]) {
      final row = find.descendant(
        of: attendance,
        matching: find.widgetWithText(Row, label),
      );
      expect(row, findsOneWidget);
      expect(
        find.descendant(of: row, matching: find.text(rate)),
        findsOneWidget,
      );
    }
    expect(find.textContaining('%'), findsNWidgets(3));
    expect(find.byKey(const Key('notification-bell')), findsNothing);
    expect(find.text('Quick actions'), findsNothing);
    expect(find.byKey(const Key('today-at-a-glance-card')), findsNothing);
  });

  testWidgets('no scheduled shifts displays the employee roster count', (
    tester,
  ) async {
    final repository = _DashboardFake(
      manager: dashboardManagerForPreview(
        totalEmployees: 2,
        scheduledToday: 0,
        clockedInNow: 0,
      ),
    );
    await tester.pumpWidget(_app(repository));
    await tester.pumpAndSettle();

    expect(find.text('of 2 on the team'), findsOneWidget);
    expect(find.text('of 0 on shift'), findsNothing);
  });

  testWidgets('shows loading then error and retries safely', (tester) async {
    final repository = _DashboardFake()
      ..pending = Completer<ManagerDashboardData>();
    await tester.pumpWidget(_app(repository));
    await tester.pump();
    expect(find.bySemanticsLabel('Preparing your dashboard…'), findsOneWidget);
    repository.pending!.completeError(const ApiException(message: 'Offline'));
    repository.pending = null;
    await tester.pumpAndSettle();
    expect(find.text('Dashboard unavailable'), findsOneWidget);
    expect(find.text('Offline'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('TODAY’S ATTENDANCE'), findsOneWidget);
  });

  testWidgets(
    'zero and large values fit a compact screen with long workspace',
    (tester) async {
      tester.view.physicalSize = const Size(320, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final repository = _DashboardFake(
        manager: dashboardManagerForPreview(
          totalEmployees: 0,
          clockedInNow: 0,
          scheduledToday: 999999999,
          lateToday: 999999999,
          missedToday: 888888888,
          onApprovedLeave: 777777777,
        ),
      );
      await tester.pumpWidget(_app(repository));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('0'), findsWidgets);
      expect(find.text('999999999 late'), findsOneWidget);
      expect(find.textContaining('Preview Workspace'), findsOneWidget);
      expect(find.text('777777777 on leave'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.byKey(const Key('manager-action-inbox')),
        250,
        scrollable: find
            .descendant(
              of: find.byKey(const Key('dashboard-content')),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expect(
        tester.getSize(find.byKey(const Key('manager-action-inbox'))).width,
        272,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('pull refresh retains cards after a background failure', (
    tester,
  ) async {
    final repository = _DashboardFake();
    await tester.pumpWidget(_app(repository));
    await tester.pumpAndSettle();
    final calls = repository.calls;
    repository.error = const ApiException(message: 'Refresh failed');
    await tester.drag(
      find.byKey(const Key('dashboard-content')),
      const Offset(0, 400),
    );
    await tester.pumpAndSettle();
    expect(repository.calls, calls + 1);
    expect(find.text('TODAY’S ATTENDANCE'), findsOneWidget);
    expect(find.text('Refresh failed'), findsOneWidget);
  });

  testWidgets('app resume performs one background dashboard refresh', (
    tester,
  ) async {
    final repository = _DashboardFake();
    await tester.pumpWidget(_app(repository));
    await tester.pumpAndSettle();
    final calls = repository.calls;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(repository.calls, calls + 1);
  });

  testWidgets('employee overview renders only employee-scoped values', (
    tester,
  ) async {
    final repository = _DashboardFake()
      ..employee = employeeDashboard(timezone: 'Africa/Cairo');
    final cubit = DashboardCubit(repository)
      ..bindSession(
        const FeatureSessionScope(
          userId: 'employee-user',
          workspaceId: dashboardWorkspaceId,
          membershipId: dashboardMembershipId,
          timezone: 'Africa/Cairo',
          role: WorkspaceRole.employee,
          workspaceName: 'Cairo Store',
        ),
      );
    addTearDown(cubit.close);
    await tester.pumpWidget(
      BlocProvider.value(
        value: cubit,
        child: BlocProvider<FlexibleAttendanceCubit>(
          create: (_) => AttendanceTestCubit(),
          child: MultiBlocProvider(
            providers: [
              BlocProvider(
                create: (_) =>
                    TasksCubit(MemoryTaskRepository(), const NoTaskReminders()),
              ),
              BlocProvider(
                create: (_) => NotificationsCubit(MockNotificationRepository()),
              ),
            ],
            child: const MaterialApp(home: EmployeeDashboardScreen()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Afternoon, Ahmed Mohamed'), findsOneWidget);
    expect(find.byKey(const Key('employee-attendance-gate')), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const Key('employee-tasks-preview')),
      180,
      scrollable: find
          .descendant(
            of: find.byKey(const Key('employee-dashboard-content')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.byKey(const Key('employee-tasks-preview')), findsOneWidget);
    expect(find.text('Pending leave'), findsNothing);
    expect(find.text('TODAY’S ATTENDANCE'), findsNothing);
  });

  testWidgets('unknown employee attendance uses a neutral label', (
    tester,
  ) async {
    final json = employeeDashboardJson(timezone: 'Etc/UTC');
    final attendance = Map<String, Object?>.from(json['attendance']! as Map)
      ..['status'] = 'A_FUTURE_BACKEND_STATUS';
    json['attendance'] = attendance;
    final repository = _DashboardFake()
      ..employee = EmployeeDashboardData.fromJson(json);
    final cubit = DashboardCubit(repository)
      ..bindSession(
        const FeatureSessionScope(
          userId: 'employee-user',
          workspaceId: dashboardWorkspaceId,
          membershipId: dashboardMembershipId,
          timezone: 'Etc/UTC',
          role: WorkspaceRole.employee,
        ),
      );
    addTearDown(cubit.close);
    await tester.pumpWidget(
      BlocProvider.value(
        value: cubit,
        child: BlocProvider<FlexibleAttendanceCubit>(
          create: (_) => AttendanceTestCubit(),
          child: MultiBlocProvider(
            providers: [
              BlocProvider(
                create: (_) =>
                    TasksCubit(MemoryTaskRepository(), const NoTaskReminders()),
              ),
              BlocProvider(
                create: (_) => NotificationsCubit(MockNotificationRepository()),
              ),
            ],
            child: const MaterialApp(home: EmployeeDashboardScreen()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Your attendance needs a status check'), findsOneWidget);
    expect(find.text('Clocked in'), findsNothing);
  });
}

Widget _app(DashboardRepository repository) => ShiftlyApp.preview(
  dashboardRepository: repository,
  employeeRepository: MockEmployeeRepository(delay: Duration.zero),
);

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shiftly/app.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/services/toast_service.dart';
import 'package:shiftly/core/session/session_coordinator.dart';
import 'package:shiftly/core/storage/active_workspace_storage.dart';
import 'package:shiftly/features/attendance/presentation/widgets/employee_leave_requests_panel.dart';
import 'package:shiftly/features/auth/domain/entities/current_user.dart';
import 'package:shiftly/features/chat/presentation/cubit/chat_groups_cubit.dart';
import 'package:shiftly/features/dashboard/data/mock_dashboard_repository.dart';
import 'package:shiftly/features/employee_experience/presentation/employee_schedule_view.dart';
import 'package:shiftly/features/employees/data/mock_employee_repository.dart';
import 'package:shiftly/features/notifications/data/mock_notification_repository.dart';
import 'package:shiftly/features/team_work/domain/team_work_repository.dart';

import 'support/accepting_invitations.dart';
import 'support/routing_auth.dart';
import 'support/routing_chat.dart';
import 'support/routing_repository.dart';
import 'support/routing_team_work.dart';

CurrentUser _routingUser(WorkspaceRole role) => CurrentUser(
  id: '4f6c53d3-8518-44d8-813e-b915cc93d203',
  createdAt: DateTime.utc(2026),
  updatedAt: DateTime.utc(2026),
  memberships: [
    WorkspaceMembership(
      id: '040e52de-05b9-46b8-80ca-e7df3ef7444b',
      role: role,
      status: MembershipStatus.active,
      workspace: const Workspace(
        id: 'c551356a-e456-4a3e-a49a-9dd0caa7e790',
        name: 'Cairo Operations',
        code: 'CAIRO',
        timezone: 'Africa/Cairo',
      ),
    ),
  ],
);

Future<RoutingAuth> _pumpRole(WidgetTester tester, WorkspaceRole role) async {
  final auth = RoutingAuth();
  final coordinator = SessionCoordinator(
    auth,
    RoutingRepository(_routingUser(role)),
    MemoryActiveWorkspaceStorage(),
  );
  await coordinator.initialize();
  await tester.pumpWidget(
    ShiftlyApp.preview(
      sessionCoordinator: coordinator,
      chatRepository: RoutingChat(),
      notificationRepository: MockNotificationRepository(),
      dashboardRepository: MockDashboardRepository(
        employeeRepository: MockEmployeeRepository(delay: Duration.zero),
        delay: Duration.zero,
        timezone: 'Africa/Cairo',
      ),
    ),
  );
  await tester.pump(const Duration(seconds: 1));
  await tester.pumpAndSettle();
  addTearDown(auth.events.close);
  return auth;
}

Future<(RoutingAuth, AcceptingInvitations)> _pumpNoWorkspace(
  WidgetTester tester,
) async {
  final auth = RoutingAuth();
  final invitations = AcceptingInvitations();
  final coordinator = SessionCoordinator(
    auth,
    RoutingRepository(
      CurrentUser(
        id: 'profile',
        createdAt: DateTime.utc(2026),
        updatedAt: DateTime.utc(2026),
        memberships: const [],
      ),
    ),
    MemoryActiveWorkspaceStorage(),
  );
  await coordinator.initialize();
  await tester.pumpWidget(
    ShiftlyApp.preview(
      sessionCoordinator: coordinator,
      invitationRepository: invitations,
      notificationRepository: MockNotificationRepository(),
      dashboardRepository: MockDashboardRepository(
        employeeRepository: MockEmployeeRepository(delay: Duration.zero),
        delay: Duration.zero,
      ),
    ),
  );
  await tester.pumpAndSettle();
  addTearDown(auth.events.close);
  return (auth, invitations);
}

Future<void> _openInvitationDetails(WidgetTester tester) async {
  final invitations = find.text('Pending invitations');
  await tester.ensureVisible(invitations);
  await tester.tap(invitations);
  await tester.pumpAndSettle();
  expect(find.text('My invitations'), findsOneWidget);
  await tester.tap(find.byKey(const Key('open-invitation-invitation-id')));
  await tester.pumpAndSettle();
  expect(find.text('Invitation details'), findsOneWidget);
}

void main() {
  testWidgets(
    'decline removes a listed invitation and keeps workspace selection open',
    (tester) async {
      final (_, invitations) = await _pumpNoWorkspace(tester);
      await _openInvitationDetails(tester);
      await tester.tap(
        find.byKey(const Key('decline-invitation-invitation-id')),
      );
      await tester.pumpAndSettle();
      expect(invitations.declinedId, 'invitation-id');
      expect(
        find.byKey(const Key('decline-invitation-invitation-id')),
        findsNothing,
      );
      expect(find.byKey(const Key('no-workspace-onboarding')), findsOneWidget);
      ToastService.dismissAll();
    },
  );
  testWidgets('an authenticated manager can open workspace invitations', (
    tester,
  ) async {
    await _pumpRole(tester, WorkspaceRole.manager);
    final context = tester.element(
      find.byKey(const Key('manager-bottom-navigation')),
    );
    GoRouter.of(context).push('/workspaces');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('workspace-access')), findsOneWidget);
    expect(find.byKey(const Key('invitation-token-field')), findsNothing);
    expect(find.byKey(const Key('invitation-code-expander')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'an existing employee can accept another workspace and switch back',
    (tester) async {
      final auth = RoutingAuth();
      final original = _routingUser(WorkspaceRole.employee);
      final repository = RoutingRepository(original);
      final invitations = AcceptingInvitations();
      invitations.onAccepted = () {
        repository.user = CurrentUser(
          id: original.id,
          createdAt: original.createdAt,
          updatedAt: original.updatedAt,
          memberships: [
            ...original.memberships,
            const WorkspaceMembership(
              id: 'accepted-membership',
              role: WorkspaceRole.employee,
              status: MembershipStatus.active,
              workspace: Workspace(
                id: 'accepted-workspace',
                name: 'Accepted workspace',
                code: 'ACCEPTED',
                timezone: 'Africa/Cairo',
              ),
            ),
          ],
        );
      };
      final coordinator = SessionCoordinator(
        auth,
        repository,
        MemoryActiveWorkspaceStorage(),
      );
      await coordinator.initialize();
      await tester.pumpWidget(
        ShiftlyApp.preview(
          sessionCoordinator: coordinator,
          invitationRepository: invitations,
          notificationRepository: MockNotificationRepository(),
          dashboardRepository: MockDashboardRepository(
            employeeRepository: MockEmployeeRepository(delay: Duration.zero),
            delay: Duration.zero,
          ),
        ),
      );
      addTearDown(auth.events.close);
      await tester.pumpAndSettle();
      await _openEmployeeWorkspaceSwitcher(tester);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('manage-workspace-invitations')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('workspace-access')), findsOneWidget);
      expect(find.text('Cairo Operations'), findsOneWidget);
      expect(find.byKey(const Key('invitation-token-field')), findsNothing);
      await _openInvitationDetails(tester);
      await tester.tap(
        find.byKey(const Key('accept-invitation-invitation-id')),
      );
      await tester.pumpAndSettle();
      expect(invitations.acceptedId, 'invitation-id');
      expect(
        coordinator.state.activeMembership?.workspace.id,
        'accepted-workspace',
      );
      await _openEmployeeWorkspaceSwitcher(tester);
      await tester.pumpAndSettle();
      expect(find.textContaining('Currently active'), findsOneWidget);
      await tester.tap(
        find.byKey(
          Key('workspace-${original.memberships.single.workspace.id}'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('apply-workspace-switch')));
      await tester.pumpAndSettle();
      expect(
        coordinator.state.activeMembership?.workspace.id,
        original.memberships.single.workspace.id,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'manager conversation covers navigation and returns to chat list',
    (tester) async {
      await _pumpRole(tester, WorkspaceRole.manager);
      await tester.tap(find.text('Chat').last);
      await tester.pumpAndSettle();
      final context = tester.element(
        find.byKey(const Key('manager-bottom-navigation')),
      );
      final groups = context.read<ChatGroupsCubit>().state.groups;
      expect(groups, isNotEmpty);
      GoRouter.of(context).push('/chat/${groups.first.id}');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('manager-bottom-navigation')), findsNothing);
      expect(find.byKey(const Key('manager-navigation-rail')), findsNothing);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('manager-bottom-navigation')),
        findsOneWidget,
      );
      expect(find.text(groups.first.name), findsOneWidget);
    },
  );
  testWidgets('employee leave shortcut opens leave directly', (tester) async {
    await _pumpRole(tester, WorkspaceRole.employee);
    await tester.tap(find.text('My Shifts').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('employee-leave-link')));
    await tester.tap(find.byKey(const Key('employee-leave-link')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('request-leave')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('backend manager role opens the manager shell', (tester) async {
    await _pumpRole(tester, WorkspaceRole.manager);
    expect(find.byKey(const Key('manager-bottom-navigation')), findsOneWidget);
    expect(find.text('TODAY’S ATTENDANCE'), findsOneWidget);
    expect(find.byKey(const Key('notification-bell')), findsNothing);
  });

  testWidgets(
    'manager task links open visible shifts and attendance branches',
    (tester) async {
      final repository = RoutingTeamWork();
      getIt.registerSingleton<TeamWorkRepository>(repository);
      addTearDown(() => getIt.unregister<TeamWorkRepository>());
      await _pumpRole(tester, WorkspaceRole.manager);
      final router = GoRouter.of(
        tester.element(find.byKey(const Key('manager-bottom-navigation'))),
      );
      for (final kind in ['SHIFT', 'OPEN', 'LATE', 'ABSENT']) {
        repository.kind = kind;
        router.push('/team-work?tab=tasks');
        await tester.pumpAndSettle();
        await tester.tap(find.text('View attendance and shifts'));
        await tester.pumpAndSettle();
        expect(
          find.text(kind == 'SHIFT' ? 'Shift templates' : 'Team records'),
          findsOneWidget,
        );
        expect(
          router.routeInformationProvider.value.uri.path,
          kind == 'SHIFT' ? '/dashboard/shifts' : '/work',
        );
        if (kind != 'SHIFT') {
          expect(
            router.routeInformationProvider.value.uri.queryParameters['tab'],
            'attendance',
          );
          expect(find.text('Your team'), findsNothing);
        }
        expect(tester.takeException(), isNull);
      }
    },
  );

  testWidgets('back from the absence shortcut returns to Action inbox', (
    tester,
  ) async {
    final repository = RoutingTeamWork()..kind = 'ABSENT';
    getIt.registerSingleton<TeamWorkRepository>(repository);
    addTearDown(() => getIt.unregister<TeamWorkRepository>());
    await _pumpRole(tester, WorkspaceRole.manager);
    await tester.tap(find.byKey(const Key('nav-2')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('work-destination-tasks')));
    await tester.pumpAndSettle();
    final shortcut = find.text('View attendance and shifts');
    await tester.drag(find.byType(ListView).first, const Offset(0, -300));
    await tester.pumpAndSettle();
    await tester.tap(shortcut);
    await tester.pumpAndSettle();
    expect(find.text('Team records'), findsOneWidget);
    expect(find.text('Your team'), findsNothing);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Action inbox'), findsOneWidget);
  });

  testWidgets(
    'work sections render a single back button and keep inbox links',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(430, 932);
      tester.view.padding = FakeViewPadding(top: 44);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetPadding);
      getIt.registerSingleton<TeamWorkRepository>(RoutingTeamWork());
      addTearDown(() => getIt.unregister<TeamWorkRepository>());
      await _pumpRole(tester, WorkspaceRole.manager);
      await tester.tap(find.byKey(const Key('nav-2')));
      await tester.pumpAndSettle();

      for (final (section, title) in const [
        ('tasks', 'Action inbox'),
        ('shifts', 'Shift templates'),
        ('personal', 'Tasks'),
        ('reports', 'Reports & payroll'),
      ]) {
        final destination = find.byKey(Key('work-destination-$section'));
        await tester.ensureVisible(destination);
        await tester.tap(destination);
        await tester.pumpAndSettle();
        expect(find.text(title), findsOneWidget);
        expect(find.text('Work hub'), findsNothing);
        final back = find.byType(BackButton);
        expect(back, findsOneWidget);
        expect(tester.getTopLeft(back).dy, greaterThanOrEqualTo(44));
        if (section == 'tasks') {
          final records = find.byKey(
            const ValueKey('manager-action-attendance'),
          );
          expect(find.text('Team records'), findsOneWidget);
          await tester.tap(records);
          await tester.pumpAndSettle();
          expect(find.text('Team records'), findsOneWidget);
          expect(find.text('Work hub'), findsNothing);
          expect(find.byType(BackButton), findsOneWidget);
          await tester.tap(find.byType(BackButton));
          await tester.pumpAndSettle();
          expect(find.text('Action inbox'), findsOneWidget);
        }
        if (section == 'personal') {
          expect(
            find.widgetWithText(ChoiceChip, 'Announcements'),
            findsNothing,
          );
        }
        await tester.tap(back);
        await tester.pumpAndSettle();
        expect(find.text('Work hub'), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('a directly opened work section has a back button to the hub', (
    tester,
  ) async {
    await _pumpRole(tester, WorkspaceRole.manager);
    final navigation = find.byKey(const Key('manager-bottom-navigation'));
    final router = GoRouter.of(tester.element(navigation));
    router.go('/work?tab=shifts');
    await tester.pumpAndSettle();
    final back = find.byType(BackButton);
    expect(back, findsOneWidget);
    await tester.tap(back);
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.toString(), '/work');
    expect(find.text('Work hub'), findsOneWidget);
  });

  testWidgets('dashboard avatar opens the manager profile', (tester) async {
    await _pumpRole(tester, WorkspaceRole.manager);
    await tester.tap(find.byKey(const Key('nav-4')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('profile-preferences')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('backend employee role opens only the employee shell', (
    tester,
  ) async {
    await _pumpRole(tester, WorkspaceRole.employee);
    expect(find.byKey(const Key('employee-dashboard-content')), findsOneWidget);
    expect(
      find.textContaining(
        RegExp(r'^(Morning|Afternoon|Evening), Preview employee$'),
      ),
      findsOneWidget,
    );
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
    expect(find.byKey(const Key('manager-bottom-navigation')), findsNothing);
    expect(find.byKey(const Key('notification-bell')), findsNothing);
    expect(find.byKey(const Key('employee-switch-workspace')), findsNothing);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Profile'), findsWidgets);
    expect(find.byKey(const Key('performance-thumbnail')), findsNothing);
    expect(find.text('My Performance'), findsNothing);
  });

  testWidgets('employee routes share one shifts destination and retain leave', (
    tester,
  ) async {
    await _pumpRole(tester, WorkspaceRole.employee);
    final router = GoRouter.of(
      tester.element(find.byKey(const Key('employee-bottom-navigation'))),
    );
    for (final tab in [
      'shifts',
      'attendance',
      'leave',
      'tasks',
      'chat',
      'profile',
    ]) {
      router.go('/employee?tab=$tab');
      await tester.pumpAndSettle();
      final navigation = tester.widget<NavigationBar>(
        find.byKey(const Key('employee-bottom-navigation')),
      );
      expect(navigation.destinations, hasLength(5));
      expect(navigation.selectedIndex, switch (tab) {
        'tasks' => 2,
        'chat' => 3,
        'profile' => 4,
        _ => 1,
      });
      if (tab == 'shifts' || tab == 'attendance') {
        expect(find.byType(EmployeeScheduleView), findsOneWidget);
      } else if (tab == 'leave') {
        expect(find.byType(EmployeeLeaveRequestsPanel), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('employee desktop navigation has the same five destinations', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await _pumpRole(tester, WorkspaceRole.employee);
    final rail = tester.widget<NavigationRail>(
      find.byKey(const Key('employee-navigation-rail')),
    );
    expect(rail.destinations, hasLength(5));
    await tester.tap(find.text('My Shifts').last);
    await tester.pumpAndSettle();
    expect(find.byType(EmployeeScheduleView), findsOneWidget);
    expect(
      tester
          .widget<NavigationRail>(
            find.byKey(const Key('employee-navigation-rail')),
          )
          .selectedIndex,
      1,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('logout replaces protected manager navigation with login', (
    tester,
  ) async {
    await _pumpRole(tester, WorkspaceRole.manager);
    await tester.tap(find.text('Profile').last);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const Key('manager-logout')),
      200,
      scrollable: find
          .descendant(
            of: find.byKey(const Key('profile-content')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('manager-logout')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('manager-logout')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm-sign-out')));
    await tester.pumpAndSettle();
    expect(find.text('Good work\nstarts here.'), findsOneWidget);
    expect(find.byKey(const Key('manager-bottom-navigation')), findsNothing);
  });

  testWidgets(
    'no-workspace onboarding offers creation and invitation acceptance',
    (tester) async {
      final (_, invitations) = await _pumpNoWorkspace(tester);
      expect(find.byKey(const Key('no-workspace-onboarding')), findsOneWidget);
      expect(find.byKey(const Key('create-workspace')), findsOneWidget);

      await _openInvitationDetails(tester);
      await tester.tap(
        find.byKey(const Key('accept-invitation-invitation-id')),
      );
      await tester.pumpAndSettle();

      expect(invitations.acceptedId, 'invitation-id');
      ToastService.dismissAll();
    },
  );
  testWidgets(
    'employee back returns to home from a tab but pops pushed sections first',
    (tester) async {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await _pumpRole(tester, WorkspaceRole.employee);
      final router = GoRouter.of(
        tester.element(find.byKey(const Key('employee-bottom-navigation'))),
      );
      router.go('/employee?tab=chat');
      await tester.pumpAndSettle();
      NavigationBar navigation() => tester.widget<NavigationBar>(
        find.byKey(const Key('employee-bottom-navigation')),
      );
      expect(navigation().selectedIndex, 3);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(navigation().selectedIndex, 0);
      router.push('/employee?tab=shifts');
      await tester.pumpAndSettle();
      expect(navigation().selectedIndex, 1);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(navigation().selectedIndex, 0);
      expect(router.canPop(), isFalse);
    },
  );
}

Future<void> _openEmployeeWorkspaceSwitcher(WidgetTester tester) async {
  await tester.tap(find.text('Profile').last);
  await tester.pumpAndSettle();
  await tester.scrollUntilVisible(
    find.byKey(const Key('profile-workspace')),
    250,
    scrollable: find
        .descendant(
          of: find.byKey(const Key('profile-content')),
          matching: find.byType(Scrollable),
        )
        .first,
  );
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('profile-workspace')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('switch-workspace')));
  await tester.pumpAndSettle();
}

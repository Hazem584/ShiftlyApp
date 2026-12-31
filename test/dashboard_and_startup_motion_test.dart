import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/theme/app_theme.dart';
import 'package:shiftly/core/widgets/animated_band.dart';
import 'package:shiftly/core/widgets/animated_fade_switch.dart';
import 'package:shiftly/core/widgets/animated_number_text.dart';
import 'package:shiftly/core/widgets/animated_press_scale.dart';
import 'package:shiftly/core/widgets/brand_loading_bar.dart';
import 'package:shiftly/core/widgets/brand_logo_halo.dart';
import 'package:shiftly/core/widgets/brand_session_loading.dart';
import 'package:shiftly/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:shiftly/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:shiftly/features/dashboard/presentation/widgets/employee_dashboard_header.dart';
import 'package:shiftly/features/dashboard/presentation/widgets/workspace_badge_pill.dart';
import 'package:shiftly/features/employee_experience/presentation/employee_punctuality_card.dart';
import 'package:shiftly/features/manager_experience/presentation/manager_attendance_overview.dart';
import 'package:shiftly/features/manager_experience/presentation/manager_punctuality_card.dart';
import 'package:shiftly/features/manager_experience/presentation/manager_review_summary.dart';
import 'package:shiftly/features/onboarding/presentation/models/onboarding_page_content.dart';
import 'package:shiftly/features/onboarding/presentation/widgets/onboarding_page_view_item.dart';
import 'package:shiftly/features/team_work/domain/team_work_models.dart';
import 'package:shiftly/features/team_work/domain/team_work_repository.dart';

import 'dashboard_fixtures.dart';

class _FakeReviewRepo implements TeamWorkRepository {
  _FakeReviewRepo(this.pending);
  final Completer<WorkPage<WorkTask>> pending;

  @override
  Future<WorkPage<WorkTask>> tasks(String workspaceId) => pending.future;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget _host(
  Widget child, {
  bool dark = false,
  String locale = 'en',
  bool disableAnimations = false,
}) => MaterialApp(
  theme: dark ? AppTheme.darkTheme() : AppTheme.lightTheme(),
  locale: Locale(locale),
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: const [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  home: MediaQuery(
    data: MediaQueryData(disableAnimations: disableAnimations),
    child: Scaffold(body: SingleChildScrollView(child: child)),
  ),
);

void main() {
  testWidgets(
    'BrandSessionLoading renders halo and loading bar cleanly across themes and locales',
    (tester) async {
      for (final (dark, locale, disabled) in [
        (false, 'en', false),
        (true, 'en', false),
        (false, 'ar', false),
        (true, 'ar', true),
      ]) {
        await tester.pumpWidget(
          MaterialApp(
            theme: dark ? AppTheme.darkTheme() : AppTheme.lightTheme(),
            locale: Locale(locale),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: MediaQuery(
              data: MediaQueryData(disableAnimations: disabled),
              child: const BrandSessionLoading(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(BrandLogoHalo), findsOneWidget);
        expect(find.byType(BrandLoadingBar), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    },
  );

  testWidgets(
    'OnboardingPageViewItem settles cleanly with gradient illustration',
    (tester) async {
      for (final (dark, disabled) in [(false, false), (true, true)]) {
        await tester.pumpWidget(
          _host(
            const OnboardingPageViewItem(
              page: OnboardingPageContent(
                'Know your next shift',
                'See your schedule, clock in with confidence, and keep track of your time.',
                Icons.schedule_rounded,
              ),
            ),
            dark: dark,
            disableAnimations: disabled,
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Know your next shift'), findsOneWidget);
        expect(find.byIcon(Icons.schedule_rounded), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    },
  );

  testWidgets(
    'EmployeeDashboardHeader renders time-aware EN/AR greetings and badge pill',
    (tester) async {
      final cases = [
        ('2026-09-29T06:00:00.000Z', 'en', 'Morning, Ahmed Mohamed'),
        ('2026-09-29T14:00:00.000Z', 'en', 'Afternoon, Ahmed Mohamed'),
        ('2026-09-29T20:00:00.000Z', 'en', 'Evening, Ahmed Mohamed'),
        ('2026-09-29T06:00:00.000Z', 'ar', 'صباح الخير، Ahmed Mohamed'),
        ('2026-09-29T14:00:00.000Z', 'ar', 'نهارك سعيد، Ahmed Mohamed'),
        ('2026-09-29T20:00:00.000Z', 'ar', 'مساء الخير، Ahmed Mohamed'),
      ];
      for (final (timestamp, locale, expected) in cases) {
        final json = employeeDashboardJson(timezone: 'Etc/UTC')
          ..['generatedAt'] = timestamp;
        final data = EmployeeDashboardData.fromJson(json);
        await tester.pumpWidget(
          _host(
            EmployeeDashboardHeader(
              data: data,
              state: DashboardLoaded(data: data),
            ),
            locale: locale,
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(WorkspaceBadgePill), findsOneWidget);
        expect(find.text(expected), findsOneWidget);
      }
    },
  );

  testWidgets(
    'punctuality cards animate percentages with AnimatedNumberText and AnimatedBand',
    (tester) async {
      const empSummary = EmployeeDashboardSummary(
        pendingLeaveRequests: 0,
        approvedLeaveRequests: 0,
        unreadNotifications: 0,
        punctualityRateMonth: 92,
        onTimeCountMonth: 11,
        lateCountMonth: 1,
        totalCheckInsMonth: 12,
      );
      const mgrSummary = ManagerDashboardSummary(
        totalEmployees: 10,
        scheduledToday: 8,
        clockedInNow: 7,
        completedToday: 0,
        lateToday: 1,
        missedToday: 0,
        onApprovedLeave: 1,
        pendingLeaveRequests: 0,
        unreadNotifications: 0,
        punctualityRateMonth: 88,
        lateCountMonth: 3,
        totalCheckInsMonth: 25,
      );
      await tester.pumpWidget(
        _host(
          const Column(
            children: [
              EmployeePunctualityCard(summary: empSummary),
              ManagerPunctualityCard(summary: mgrSummary),
            ],
          ),
          disableAnimations: true,
        ),
      );
      await tester.pump();
      expect(find.byType(AnimatedNumberText), findsNWidgets(2));
      expect(find.byType(AnimatedBand), findsNWidgets(2));
      expect(find.text('92%'), findsOneWidget);
      expect(find.text('88%'), findsOneWidget);

      await tester.pumpWidget(
        _host(
          const Column(
            children: [
              EmployeePunctualityCard(summary: empSummary),
              ManagerPunctualityCard(summary: mgrSummary),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('92%'), findsOneWidget);
      expect(find.text('88%'), findsOneWidget);
    },
  );

  testWidgets(
    'ManagerAttendanceOverview uses a gradient without extra percentage labels',
    (tester) async {
      const summary = ManagerDashboardSummary(
        totalEmployees: 12,
        scheduledToday: 4,
        clockedInNow: 2,
        completedToday: 0,
        lateToday: 1,
        missedToday: 0,
        onApprovedLeave: 1,
        pendingLeaveRequests: 0,
        unreadNotifications: 0,
      );
      for (final dark in [false, true]) {
        await tester.pumpWidget(
          _host(const ManagerAttendanceOverview(summary: summary), dark: dark),
        );
        await tester.pumpAndSettle();
        final container = tester.widget<Container>(
          find
              .descendant(
                of: find.byType(ManagerAttendanceOverview),
                matching: find.byType(Container),
              )
              .first,
        );
        final decoration = container.decoration! as BoxDecoration;
        expect(decoration.gradient, isA<LinearGradient>());
        expect(find.textContaining('%'), findsNWidgets(3));
      }
    },
  );

  testWidgets(
    'ManagerReviewSummary crossfades loading to loaded tile with animated count',
    (tester) async {
      final previous = getIt.isRegistered<TeamWorkRepository>()
          ? getIt<TeamWorkRepository>()
          : null;
      final completer = Completer<WorkPage<WorkTask>>();
      if (getIt.isRegistered<TeamWorkRepository>()) {
        await getIt.unregister<TeamWorkRepository>();
      }
      getIt.registerSingleton<TeamWorkRepository>(_FakeReviewRepo(completer));
      addTearDown(() async {
        if (getIt.isRegistered<TeamWorkRepository>()) {
          await getIt.unregister<TeamWorkRepository>();
        }
        if (previous != null) {
          getIt.registerSingleton<TeamWorkRepository>(previous);
        }
      });

      await tester.pumpWidget(
        _host(const ManagerReviewSummary(workspaceId: 'ws-1')),
      );
      await tester.pump();
      expect(find.byType(AnimatedFadeSwitch), findsWidgets);
      expect(find.byKey(const ValueKey('review-loading')), findsOneWidget);

      completer.complete(
        WorkPage([
          WorkTask.fromJson({
            'id': 't1',
            'kind': 'LEAVE',
            'name': 'Leave request',
            'createdAt': '2026-09-29T08:00:00.000Z',
          }),
          WorkTask.fromJson({
            'id': 't2',
            'kind': 'CORRECTION',
            'name': 'Correction',
            'createdAt': '2026-09-29T08:05:00.000Z',
          }),
        ], 2),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('review-loaded')), findsOneWidget);
      expect(find.byType(AnimatedNumberText), findsOneWidget);
      expect(find.byType(AnimatedPressScale), findsOneWidget);
      expect(find.text('2 pending'), findsOneWidget);
    },
  );
}

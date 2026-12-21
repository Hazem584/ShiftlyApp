import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/dashboard/presentation/widgets/dashboard_actions.dart';

void main() {
  for (final employee in [true, false]) {
    for (final compact in [true, false]) {
      testWidgets('Dashboard navigation employee=$employee compact=$compact', (
        tester,
      ) async {
        final links = employee
            ? {
                'employee-assigned-tasks': '/assigned-tasks',
                'employee-history-link': '/employee?tab=history',
              }
            : {
                'dashboard-records': '/work?tab=attendance',
                'dashboard-calendar': '/work?tab=calendar',
              };
        final router = GoRouter(
          routes: [
            GoRoute(
              path: '/',
              builder: (_, _) => Scaffold(
                body: MediaQuery(
                  data: MediaQueryData(
                    textScaler: TextScaler.linear(compact ? 2 : 1),
                  ),
                  child: SizedBox(
                    width: compact ? 280 : 420,
                    child: employee
                        ? const DashboardActions.employee()
                        : const DashboardActions.manager(),
                  ),
                ),
              ),
            ),
            for (final path in ['/work', '/employee', '/assigned-tasks'])
              GoRoute(
                path: path,
                builder: (_, state) =>
                    Scaffold(body: Text(state.uri.toString())),
              ),
          ],
        );
        addTearDown(router.dispose);
        await tester.pumpWidget(
          MaterialApp.router(
            routerConfig: router,
            locale: Locale(compact ? 'ar' : 'en'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.byType(FilledButton), findsNWidgets(2));
        final first = tester.getRect(find.byKey(Key(links.keys.first)));
        final last = tester.getRect(find.byKey(Key(links.keys.last)));
        expect(
          last.top,
          compact ? greaterThan(first.bottom) : equals(first.top),
        );
        final handle = tester.ensureSemantics();
        try {
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        } finally {
          handle.dispose();
        }
        for (final entry in links.entries) {
          await tester.tap(find.byKey(Key(entry.key)));
          await tester.pumpAndSettle();
          expect(find.text(entry.value), findsOneWidget);
          router.pop();
          await tester.pumpAndSettle();
          expect(find.byKey(Key(entry.key)), findsOneWidget);
        }
      });
    }
  }
}

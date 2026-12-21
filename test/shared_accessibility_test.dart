import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/theme/app_theme.dart';
import 'package:shiftly/core/theme/employee_design.dart';
import 'package:shiftly/core/widgets/app_tab_selector.dart';
import 'package:shiftly/core/widgets/refresh_progress_bar.dart';
import 'package:shiftly/features/employee_experience/presentation/employee_tile.dart';
import 'package:shiftly/features/manager_experience/presentation/manager_action_links.dart';

void main() {
  for (final arabic in [true, false]) {
    testWidgets('Large labels and reduced motion, arabic = $arabic', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      try {
        var selected = -1;
        await tester.pumpWidget(
          MaterialApp(
            theme: EmployeeDesign.theme(
              arabic ? AppTheme.darkTheme() : AppTheme.lightTheme(),
              arabic: arabic,
            ),
            locale: Locale(arabic ? 'ar' : 'en'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            home: Scaffold(
              body: MediaQuery(
                data: const MediaQueryData(
                  textScaler: TextScaler.linear(2),
                  disableAnimations: true,
                ),
                child: SizedBox(
                  width: 300,
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        const RefreshProgressBar(visible: true),
                        AppTabSelector(
                          labels: const ['Attendance', 'Calendar'],
                          selectedIndex: 0,
                          onSelected: (v) => selected = v,
                        ),
                        EmployeeTile(
                          title: arabic
                              ? 'الحضور والانصراف'
                              : 'Attendance history',
                          onTap: () {},
                        ),
                        const ManagerActionLinks(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(LinearProgressIndicator), findsNothing);
        expect(find.text(arabic ? 'بنحدّث…' : 'Updating…'), findsOneWidget);
        expect(tester.takeException(), isNull);
        final buttons = find.byType(TextButton);
        expect(tester.getSize(buttons.first).height, greaterThanOrEqualTo(48));
        await tester.tap(buttons.last);
        expect(selected, 1);
        await tester.ensureVisible(
          find.byKey(const ValueKey('manager-action-calendar')),
        );
        await tester.pumpAndSettle();
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        expect(tester.takeException(), isNull);
      } finally {
        handle.dispose();
      }
    });
  }
}

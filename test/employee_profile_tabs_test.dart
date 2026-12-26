import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/models/employee.dart';
import 'package:shiftly/core/theme/app_theme.dart';
import 'package:shiftly/features/employees/presentation/widgets/employee_details_loaded_body.dart';
import 'package:shiftly/features/employees/presentation/widgets/employee_documents_section.dart';

Employee _sampleEmployee() => Employee(
  id: 'emp-1',
  fullName: 'Adel Emam',
  phone: '+201000000001',
  email: 'adel@shiftly.app',
  jobTitle: 'Senior Associate',
  location: null,
  shift: null,
  startDate: DateTime(2026, 1, 15),
  employmentStatus: EmploymentStatus.active,
  attendanceStatus: AttendanceStatus.present,
  monthlySalary: 8000,
  hourlyRate: 50,
);

Widget _host({Locale locale = const Locale('en')}) => MaterialApp(
  locale: locale,
  theme: AppTheme.lightTheme(),
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: const [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  home: Scaffold(
    body: EmployeeDetailsLoadedBody(
      employee: _sampleEmployee(),
      workspaceId: 'ws-1',
      membershipId: 'emp-1',
      timezone: 'Africa/Cairo',
    ),
  ),
);

void main() {
  testWidgets('profile renders 4 tabs and lazy-loads documents', (
    tester,
  ) async {
    await tester.pumpWidget(_host());
    await tester.pumpAndSettle();

    expect(find.text('Overview'), findsOneWidget);
    expect(find.text('Payroll'), findsOneWidget);
    expect(find.text('Schedule'), findsOneWidget);
    expect(find.text('Documents'), findsOneWidget);
    expect(find.text('Contact information'), findsOneWidget);
    expect(find.text('Work details'), findsOneWidget);
    expect(find.text('On shift'), findsOneWidget);
    expect(find.byType(EmployeeDocumentsSection), findsNothing);

    await tester.tap(find.text('Payroll'));
    await tester.pumpAndSettle();
    expect(find.text('Salary & hourly rate'), findsOneWidget);

    await tester.tap(find.text('Schedule'));
    await tester.pumpAndSettle();
    expect(find.text('Baseline schedule'), findsOneWidget);
    expect(find.text('Extra shifts'), findsOneWidget);

    await tester.ensureVisible(find.text('Documents'));
    await tester.tap(find.text('Documents'));
    await tester.pumpAndSettle();
    expect(
      DefaultTabController.of(
        tester.element(find.byKey(const Key('employee-profile-tabs'))),
      ).index,
      3,
    );
    expect(
      find.byType(EmployeeDocumentsSection, skipOffstage: false),
      findsOneWidget,
    );
  });

  testWidgets('profile renders cleanly in Arabic RTL at 360px width', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_host(locale: const Locale('ar')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('employee-profile-tabs')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

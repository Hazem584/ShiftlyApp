import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/serialization/api_model_parser.dart';
import 'package:shiftly/core/theme/app_theme.dart';
import 'package:shiftly/features/attendance/domain/entities/shift_models.dart';
import 'package:shiftly/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:shiftly/features/auth/domain/entities/current_user.dart';
import 'package:shiftly/features/dashboard/domain/entities/employee_dashboard_summary.dart';
import 'package:shiftly/features/employee_experience/presentation/employee_my_payroll_sheet.dart';

class _FakeAttendanceRepo implements AttendanceRepository {
  @override
  Future<AttendancePage> listMyAttendance(
    String workspaceId,
    AttendanceQuery query,
  ) async => AttendancePage(
    data: [
      AttendanceRecordApi(
        id: 'att-1',
        workspaceId: workspaceId,
        shiftId: null,
        employeeMembershipId: 'emp-1',
        clockInAt: DateTime(2026, 12, 10, 8),
        clockOutAt: DateTime(2026, 12, 10, 19),
        reviewStatus: AttendanceReviewStatus.approved,
        minutesLate: 25,
        overtimeMinutes: 120,
        operationalDate: '2026-12-10',
        templateName: 'Morning shift',
        createdAt: DateTime(2026, 12, 10, 8),
        updatedAt: DateTime(2026, 12, 10, 19),
        employee: const ShiftEmployeeSummary(
          membershipId: 'emp-1',
          profileId: 'prof-1',
          role: WorkspaceRole.employee,
          membershipStatus: MembershipStatus.active,
          fullName: 'Adel Emam',
          jobTitle: 'Associate',
        ),
      ),
    ],
    pagination: const ApiPagination(
      page: 1,
      limit: 100,
      total: 1,
      totalPages: 1,
    ),
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

EmployeeDashboardSummary _summary() => const EmployeeDashboardSummary(
  pendingLeaveRequests: 0,
  approvedLeaveRequests: 0,
  unreadNotifications: 0,
  monthlySalary: 8000,
  hourlyRate: 50,
  payrollWorkDays: 26,
  overtimeMinutesMonth: 120,
  overtimePayMonth: 100,
  lateCountMonth: 1,
  lateMinutesMonth: 25,
  lateDeductionMonth: 50,
  basePayMonth: 8000,
  netPayMonth: 8050,
);

Widget _app({Locale locale = const Locale('en')}) => MaterialApp(
  locale: locale,
  theme: AppTheme.lightTheme(),
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: const [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  home: Scaffold(body: EmployeeMyPayrollSheet(summary: _summary())),
);

void main() {
  setUp(() {
    if (getIt.isRegistered<AttendanceRepository>()) {
      getIt.unregister<AttendanceRepository>();
    }
    getIt.registerSingleton<AttendanceRepository>(_FakeAttendanceRepo());
  });

  tearDown(() {
    if (getIt.isRegistered<AttendanceRepository>()) {
      getIt.unregister<AttendanceRepository>();
    }
  });

  testWidgets('tapping overtime and lateness rows opens breakdown sheets', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('payroll-row-overtime')));
    await tester.tap(find.byKey(const Key('payroll-row-overtime')));
    await tester.pumpAndSettle();
    expect(find.text('Overtime breakdown'), findsOneWidget);
    Navigator.of(tester.element(find.text('Overtime breakdown'))).pop();
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('payroll-row-lateness')));
    await tester.tap(find.byKey(const Key('payroll-row-lateness')));
    await tester.pumpAndSettle();
    expect(find.text('Lateness breakdown'), findsOneWidget);
    Navigator.of(tester.element(find.text('Lateness breakdown'))).pop();
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.byKey(const Key('toggle-salary-visibility')),
    );
    await tester.tap(find.byKey(const Key('toggle-salary-visibility')));
    await tester.pumpAndSettle();
    expect(find.text('••••••'), findsWidgets);
  });

  testWidgets('payroll sheet renders cleanly in Arabic RTL', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_app(locale: const Locale('ar')));
    await tester.pumpAndSettle();
    expect(find.text('تفاصيل الإضافي'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

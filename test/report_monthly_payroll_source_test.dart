import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/core/models/employee.dart';
import 'package:shiftly/core/serialization/api_model_parser.dart';
import 'package:shiftly/features/attendance/domain/repositories/attendance_calendar_repository.dart';
import 'package:shiftly/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:shiftly/features/employees/domain/repositories/employee_repository.dart';
import 'package:shiftly/features/payroll/domain/payroll_repository.dart';
import 'package:shiftly/features/reports/data/api_attendance_report_repository.dart';
import 'package:shiftly/features/reports/data/report_monthly_payroll_source.dart';
import 'package:shiftly/features/reports/domain/attendance_report.dart';

import 'support/report_fixtures.dart';

Map<String, Object?> _summaryJson(num netPay) => {
  'pendingLeaveRequests': 0,
  'approvedLeaveRequests': 0,
  'unreadNotifications': 0,
  'netPayMonth': netPay,
};

Dio _stubDio(
  Future<Response<Object?>> Function(RequestOptions options) handler,
) {
  final dio = Dio();
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, interceptorHandler) async {
        try {
          interceptorHandler.resolve(await handler(options));
        } on DioException catch (error) {
          interceptorHandler.reject(error);
        }
      },
    ),
  );
  return dio;
}

void main() {
  final fullMonth = ReportRange(
    DateTime.utc(2026, 10, 1),
    DateTime.utc(2026, 10, 31),
  );
  const employees = [
    ReportEmployee('emp-1', 'Sara', monthlySalary: 8000),
    ReportEmployee('emp-2', 'Omar', monthlySalary: 6000),
  ];

  test(
    'loads all employees monthly payroll in one bulk HTTP request',
    () async {
      final calls = <RequestOptions>[];
      final dio = _stubDio((options) async {
        calls.add(options);
        return Response(
          requestOptions: options,
          statusCode: 200,
          data: {
            'employees': {
              'emp-1': _summaryJson(7500),
              'emp-2': _summaryJson(5900),
            },
          },
        );
      });

      final result = await fetchMonthlyReportPayroll(
        dio,
        'ws-1',
        fullMonth,
        employees,
        () => true,
      );

      expect(calls, hasLength(1));
      expect(calls.single.path, '/workspaces/ws-1/dashboard/payroll');
      expect(calls.single.queryParameters, {'date': '2026-10-01'});
      expect(result['emp-1']?.netPayMonth, 7500);
      expect(result['emp-2']?.netPayMonth, 5900);
    },
  );

  test('falls back to per-employee endpoint only on HTTP 404', () async {
    final paths = <String>[];
    final dio = _stubDio((options) async {
      paths.add(options.path);
      if (options.path.endsWith('/dashboard/payroll')) {
        throw DioException(
          requestOptions: options,
          response: Response(requestOptions: options, statusCode: 404),
          type: DioExceptionType.badResponse,
        );
      }
      return Response(
        requestOptions: options,
        statusCode: 200,
        data: _summaryJson(options.path.contains('emp-1') ? 7000 : 5000),
      );
    });

    final result = await fetchMonthlyReportPayroll(
      dio,
      'ws-1',
      fullMonth,
      employees,
      () => true,
    );

    expect(paths, [
      '/workspaces/ws-1/dashboard/payroll',
      '/workspaces/ws-1/dashboard/employees/emp-1/payroll',
      '/workspaces/ws-1/dashboard/employees/emp-2/payroll',
    ]);
    expect(result['emp-1']?.netPayMonth, 7000);
    expect(result['emp-2']?.netPayMonth, 5000);
  });

  test('skips HTTP requests for non-full-month or empty roster', () async {
    var count = 0;
    final dio = _stubDio((options) async {
      count += 1;
      return Response(requestOptions: options, statusCode: 200, data: {});
    });
    final partial = ReportRange(
      DateTime.utc(2026, 10, 1),
      DateTime.utc(2026, 10, 15),
    );
    expect(
      await fetchMonthlyReportPayroll(
        dio,
        'ws-1',
        partial,
        employees,
        () => true,
      ),
      isEmpty,
    );
    expect(
      await fetchMonthlyReportPayroll(
        dio,
        'ws-1',
        fullMonth,
        const [],
        () => true,
      ),
      isEmpty,
    );
    expect(count, 0);
  });

  test(
    'starts calendar, payroll entries, and bulk payroll fetches concurrently',
    () async {
      final calendarGate = Completer<AttendanceCalendarMonth>();
      final ledgerGate = Completer<PayrollEntriesBundle>();
      final bulkGate = Completer<Response<Object?>>();
      var started = 0;

      final dio = _stubDio((options) {
        started += 1;
        return bulkGate.future;
      });
      final repo = ApiAttendanceReportRepository(
        _FakeAttendance(),
        _FakeEmployees(),
        calendar: _FakeCalendar(() {
          started += 1;
          return calendarGate.future;
        }),
        payroll: _FakePayroll(() {
          started += 1;
          return ledgerGate.future;
        }),
        dio: dio,
      );

      final future = repo.load(
        workspaceId: 'ws-1',
        workspaceName: 'HQ',
        timezone: 'Africa/Cairo',
        range: fullMonth,
        isCurrent: () => true,
      );

      await pumpEventQueue();
      expect(started, 3);

      calendarGate.complete(
        AttendanceCalendarMonth(
          year: 2026,
          month: 10,
          timezone: 'Africa/Cairo',
          days: const {},
        ),
      );
      ledgerGate.complete(
        const PayrollEntriesBundle(
          policy: WorkspacePayrollPolicy(),
          entries: [],
        ),
      );
      bulkGate.complete(
        Response(
          requestOptions: RequestOptions(
            path: '/workspaces/ws-1/dashboard/payroll',
          ),
          statusCode: 200,
          data: {
            'employees': {'emp-1': _summaryJson(8000)},
          },
        ),
      );

      final report = await future;
      expect(report.monthlyPayroll['emp-1']?.netPayMonth, 8000);
    },
  );
}

class _FakeAttendance implements AttendanceRepository {
  @override
  Future<AttendancePage> listWorkspaceAttendance(
    String workspaceId,
    AttendanceQuery query,
  ) async => const AttendancePage(
    data: [],
    pagination: ApiPagination(page: 1, limit: 100, total: 0, totalPages: 0),
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeEmployees implements EmployeeRepository {
  @override
  Future<EmployeePage> listEmployees({
    required String workspaceId,
    String search = '',
    EmployeeStatusFilter? status,
    EmployeeAttendanceFilter? attendance,
    int page = 1,
    int limit = 20,
  }) async => EmployeePage(
    data: [rosterEmployee('emp-1').copyWithSalary(8000)],
    page: 1,
    limit: 100,
    total: 1,
    totalPages: 1,
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

extension on Employee {
  Employee copyWithSalary(double salary) => Employee(
    id: id,
    fullName: fullName,
    phone: phone,
    email: email,
    jobTitle: jobTitle,
    location: location,
    shift: shift,
    startDate: startDate,
    employmentStatus: employmentStatus,
    monthlySalary: salary,
  );
}

class _FakeCalendar implements AttendanceCalendarRepository {
  _FakeCalendar(this._onLoad);
  final Future<AttendanceCalendarMonth> Function() _onLoad;
  @override
  Future<AttendanceCalendarMonth> loadMonth({
    required String workspaceId,
    required String timezone,
    required int year,
    required int month,
  }) => _onLoad();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakePayroll implements PayrollRepository {
  _FakePayroll(this._onList);
  final Future<PayrollEntriesBundle> Function() _onList;
  @override
  Future<PayrollEntriesBundle> listEntries(
    String workspaceId, {
    String? employeeMembershipId,
    String? kind,
    String? status,
    String? from,
    String? to,
  }) => _onList();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

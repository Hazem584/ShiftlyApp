import 'package:dio/dio.dart';
import 'package:shiftly/app/app_composition_state.dart';
import 'package:shiftly/features/attendance/data/api_attendance_calendar_repository.dart';
import 'package:shiftly/features/attendance/domain/repositories/attendance_calendar_repository.dart';
import 'package:shiftly/features/attendance/presentation/cubit/attendance_calendar_cubit.dart';
import 'package:shiftly/features/attendance/presentation/cubit/employee_attendance_calendar_cubit.dart';
import 'package:shiftly/features/payroll/domain/payroll_repository.dart';
import 'package:shiftly/features/reports/data/api_attendance_report_repository.dart';
import 'package:shiftly/features/reports/presentation/attendance_reports_cubit.dart';

void initializeCalendarsAndReports(
  AppCompositionState c,
  T? Function<T extends Object>() registered,
) {
  final dio = registered<Dio>();
  final calendar =
      registered<AttendanceCalendarRepository>() ??
      ApiAttendanceCalendarRepository(c.attendance, c.leaveRequests, dio: dio);
  c.attendanceCalendarCubit = AttendanceCalendarCubit(calendar);
  c.employeeAttendanceCalendarCubit = EmployeeAttendanceCalendarCubit(
    ApiAttendanceCalendarRepository(
      c.attendance,
      c.leaveRequests,
      dio: dio,
      employeeOnly: true,
    ),
  );
  c.attendanceReportsCubit = AttendanceReportsCubit(
    ApiAttendanceReportRepository(
      c.attendance,
      c.employees,
      calendar: calendar,
      ledgerClient: dio,
      payroll: registered<PayrollRepository>(),
      dio: dio,
    ),
  );
}

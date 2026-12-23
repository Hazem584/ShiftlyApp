import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:shiftly/features/attendance/data/api_attendance_calendar_repository.dart';
import 'package:shiftly/features/attendance/data/api_attendance_repository.dart';
import 'package:shiftly/features/attendance/data/api_leave_request_repository.dart';
import 'package:shiftly/features/attendance/domain/repositories/attendance_calendar_repository.dart';
import 'package:shiftly/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:shiftly/features/attendance/domain/repositories/leave_request_repository.dart';

void registerAttendanceReads(GetIt t) {
  t
    ..registerLazySingleton<AttendanceRepository>(
      () => ApiAttendanceRepository(t()),
    )
    ..registerLazySingleton<LeaveRequestRepository>(
      () => ApiLeaveRequestRepository(t()),
    )
    ..registerLazySingleton<AttendanceCalendarRepository>(
      () => ApiAttendanceCalendarRepository(t(), t(), dio: t<Dio>()),
    );
}

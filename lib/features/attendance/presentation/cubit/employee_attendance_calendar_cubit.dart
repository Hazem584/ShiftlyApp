import 'package:shiftly/features/attendance/presentation/cubit/attendance_calendar_cubit.dart';

class EmployeeAttendanceCalendarCubit extends AttendanceCalendarCubit {
  EmployeeAttendanceCalendarCubit(super.repository) : super(employee: true);
  Future<void> showWeek(DateTime date) async {
    final session = scope;
    if (session == null) return;
    requestId++;
    requestActive = false;
    followUpRequested = false;
    emit(
      AttendanceCalendarState(
        year: date.year,
        month: date.month,
        selectedDate: date,
        loading: true,
      ),
    );
    await performLoad(session, date.year, date.month);
  }
}

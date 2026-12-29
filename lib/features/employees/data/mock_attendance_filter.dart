import 'package:shiftly/core/models/employee.dart';
import 'package:shiftly/features/employees/domain/repositories/employee_repository.dart';

bool matchesAttendance(Employee employee, EmployeeAttendanceFilter filter) =>
    employee.employmentStatus == EmploymentStatus.active &&
    switch (filter) {
      EmployeeAttendanceFilter.onShift =>
        employee.attendanceStatus == AttendanceStatus.present ||
            employee.attendanceStatus == AttendanceStatus.late,
      EmployeeAttendanceFilter.present =>
        employee.attendanceStatus == AttendanceStatus.present,
      EmployeeAttendanceFilter.late =>
        employee.attendanceStatus == AttendanceStatus.late,
      EmployeeAttendanceFilter.absent =>
        employee.attendanceStatus == AttendanceStatus.absent,
    };

EmployeeTeamSummary mockTeamSummary(List<Employee> employees) {
  int count(EmployeeAttendanceFilter filter) =>
      employees.where((e) => matchesAttendance(e, filter)).length;
  return EmployeeTeamSummary(
    onShift: count(EmployeeAttendanceFilter.onShift),
    present: count(EmployeeAttendanceFilter.present),
    late: count(EmployeeAttendanceFilter.late),
    absent: count(EmployeeAttendanceFilter.absent),
  );
}

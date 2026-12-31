import 'package:shiftly/core/error/api_exception.dart';
import 'package:shiftly/core/error/failure.dart';

import '../domain/attendance_report.dart';
import 'attendance_reports_state.dart';

AttendanceReportsState reportFailure(
  ReportRange chosenRange,
  ReportPeriod chosenPeriod,
  String? empId,
  Object error,
) => AttendanceReportsState(
  range: chosenRange,
  period: chosenPeriod,
  employeeId: empId,
  failure: error is ApiException
      ? error.toFailure()
      : const Failure(message: 'Unable to load attendance report.'),
);

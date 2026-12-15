import 'package:dio/dio.dart';
import 'package:shiftly/core/serialization/api_model_parser.dart';
import 'package:shiftly/features/attendance/domain/entities/attendance_month_control.dart';
import 'package:shiftly/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:shiftly/features/attendance/domain/repositories/leave_request_repository.dart';

const _pageSize = 100;
const _maximumPages = 1000;

Future<AttendanceMonthControl> fetchCalendarControls(
  Dio? dio,
  String workspaceId,
  int year,
  int month,
) async {
  if (dio == null) return const AttendanceMonthControl();
  final response = await dio.get<Object?>(
    '/workspaces/$workspaceId/attendance-controls',
    queryParameters: {'year': year, 'month': month},
  );
  return AttendanceMonthControl.fromJson(ApiModelParser.map(response.data));
}

Future<List<AttendanceRecordApi>> fetchAllCalendarAttendance({
  required AttendanceRepository attendance,
  required bool employeeOnly,
  required String workspaceId,
  required DateTime from,
  required DateTime to,
}) async {
  final values = <AttendanceRecordApi>[];
  for (var page = 1; page <= _maximumPages; page++) {
    final query = AttendanceQuery(
      page: page,
      limit: _pageSize,
      from: from,
      to: to,
    );
    final result = employeeOnly
        ? await attendance.listMyAttendance(workspaceId, query)
        : await attendance.listWorkspaceAttendance(workspaceId, query);
    values.addAll(result.data);
    if (!_hasNext(result.pagination, page)) return _dedupe(values, (e) => e.id);
  }
  throw const FormatException('Attendance pagination exceeded its safe limit');
}

Future<List<LeaveRequestRecord>> fetchAllCalendarLeave({
  required LeaveRequestRepository leaveRequests,
  required bool employeeOnly,
  required String workspaceId,
  required DateTime from,
  required DateTime to,
}) async {
  final values = <LeaveRequestRecord>[];
  for (var page = 1; page <= _maximumPages; page++) {
    final query = LeaveRequestQuery(
      page: page,
      limit: _pageSize,
      from: from,
      to: to,
      status: LeaveRequestStatus.approved,
    );
    final result = employeeOnly
        ? await leaveRequests.listMine(workspaceId, query)
        : await leaveRequests.listWorkspace(workspaceId, query);
    values.addAll(result.data);
    if (!_hasNext(result.pagination, page)) return _dedupe(values, (e) => e.id);
  }
  throw const FormatException('Leave pagination exceeded its safe limit');
}

bool _hasNext(ApiPagination pagination, int requestedPage) {
  if (pagination.page != requestedPage || pagination.totalPages < 0) {
    throw const FormatException('Invalid pagination response');
  }
  return requestedPage < pagination.totalPages;
}

List<T> _dedupe<T>(List<T> values, String Function(T) id) {
  final ids = <String>{};
  return values.where((value) => ids.add(id(value))).toList(growable: false);
}

import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/features/attendance/domain/repositories/attendance_repository.dart';

class FakeAttendance implements AttendanceRepository {
  @override
  Future<AttendanceRecordApi> getWorkspaceAttendance(
    String workspaceId,
    String attendanceId,
  ) async => throw Exception('network');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

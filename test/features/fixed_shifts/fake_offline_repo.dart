import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/features/fixed_shifts/data/preview_fixed_shift_repository.dart';
import 'package:shiftly/features/fixed_shifts/domain/repositories/fixed_shift_repository.dart';
import 'package:shiftly/features/fixed_shifts/domain/repositories/offline_capable_fixed_shift_repository.dart';

class FakeOfflineRepo extends PreviewFixedShiftRepository
    implements OfflineCapableFixedShiftRepository {
  int clockInCalls = 0;
  DateTime? lastOfflineTime;
  String? lastSelfie;
  AttendanceLocationPoint? lastLocation;

  @override
  Future<FlexibleAttendance> flexibleClockInOffline({
    required String workspaceId,
    required String shiftTemplateId,
    required String clientAttendanceId,
    required DateTime offlineRecordedAt,
    String? assignmentId,
    String? extraAuthorizationId,
    AttendanceLocationPoint? location,
    String? selfieBase64,
  }) async {
    clockInCalls += 1;
    lastOfflineTime = offlineRecordedAt;
    lastSelfie = selfieBase64;
    lastLocation = location;
    return FlexibleAttendance(
      id: 'att-1',
      workspaceId: workspaceId,
      employeeMembershipId: 'm-1',
      shiftTemplateId: shiftTemplateId,
      clientAttendanceId: clientAttendanceId,
      source: AttendanceSource.template,
      clockInAt: offlineRecordedAt,
      reviewStatus: 'PENDING',
      minutesLate: 0,
      createdAt: offlineRecordedAt,
      updatedAt: offlineRecordedAt,
    );
  }

  @override
  Future<FlexibleAttendance> flexibleClockOutOffline(
    String attendanceId, {
    required DateTime offlineRecordedAt,
    AttendanceLocationPoint? location,
  }) async => throw UnimplementedError();
}

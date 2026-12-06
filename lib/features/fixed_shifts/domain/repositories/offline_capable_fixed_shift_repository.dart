import 'package:shiftly/features/fixed_shifts/domain/repositories/fixed_shift_repository.dart';

abstract interface class OfflineCapableFixedShiftRepository
    implements FixedShiftRepository {
  Future<FlexibleAttendance> flexibleClockInOffline({
    required String workspaceId,
    required String shiftTemplateId,
    required String clientAttendanceId,
    required DateTime offlineRecordedAt,
    String? assignmentId,
    String? extraAuthorizationId,
    AttendanceLocationPoint? location,
    String? selfieBase64,
  });

  Future<FlexibleAttendance> flexibleClockOutOffline(
    String attendanceId, {
    required DateTime offlineRecordedAt,
    AttendanceLocationPoint? location,
  });
}

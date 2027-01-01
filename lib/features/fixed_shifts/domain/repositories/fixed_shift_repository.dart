import 'package:shiftly/core/models/attendance_location_point.dart';
import 'package:shiftly/features/fixed_shifts/domain/entities/fixed_shift_models.dart';

export 'package:shiftly/core/models/attendance_location_point.dart';
export 'package:shiftly/features/fixed_shifts/domain/entities/fixed_shift_models.dart';

abstract interface class FixedShiftRepository {
  Future<ShiftTemplatePage> listTemplates(
    String workspaceId, {
    bool includeArchived = false,
    int page = 1,
    int limit = 100,
  });
  Future<ShiftTemplate> getTemplate(String workspaceId, String templateId);
  Future<ShiftTemplate> createTemplate(
    String workspaceId,
    ShiftTemplateInput input,
  );
  Future<ShiftTemplate> updateTemplate(
    String workspaceId,
    String templateId,
    ShiftTemplateInput input,
  );
  Future<ShiftTemplate> archiveTemplate(String workspaceId, String templateId);
  Future<WorkPatternHistory> getWorkPatterns(
    String workspaceId,
    String membershipId, {
    int page = 1,
    int limit = 20,
  });
  Future<WorkPattern> replaceWorkPattern(
    String workspaceId,
    String membershipId, {
    required String shiftTemplateId,
    required List<int> expectedWeekdays,
    required String effectiveFrom,
  });
  Future<ShiftTemplatePage> listMyTemplates(
    String workspaceId, {
    int page = 1,
    int limit = 100,
  });
  Future<TemplateEligibility> getEligibility(String workspaceId);
  Future<FlexibleAttendance?> getCurrentAttendance(String workspaceId);
  Future<FlexibleAttendance> flexibleClockIn({
    required String workspaceId,
    required String shiftTemplateId,
    required String clientAttendanceId,
    String? assignmentId,
    String? extraAuthorizationId,
    AttendanceLocationPoint? location,
    String? selfieBase64,
    String? deviceId,
    String? deviceName,
    bool? livenessVerified,
  });
  Future<FlexibleAttendance> flexibleClockOut(
    String attendanceId, {
    AttendanceLocationPoint? location,
    String? deviceId,
    String? deviceName,
  });
  Future<PendingClockIn?> loadPendingClockIn({
    required String userId,
    required String workspaceId,
    required String membershipId,
    required String templateId,
  });
  Future<FlexibleAttendance?> findPendingAttendance(PendingClockIn value);
  Future<void> savePendingClockIn(PendingClockIn value);
  Future<void> clearPendingClockIn(PendingClockIn value);
}

import 'package:shiftly/features/team_work/domain/team_work_models.dart';

abstract interface class TeamWorkRepository {
  Future<WorkPage<WorkTask>> tasks(String workspaceId);
  Future<WorkPage<CorrectionRequest>> corrections(
    String workspaceId, {
    int page = 1,
    String? status,
  });
  Future<CorrectionRequest> correction(String workspaceId, String id);
  Future<void> requestCorrection(
    String workspaceId, {
    required String attendanceId,
    required DateTime clockIn,
    required DateTime clockOut,
    required String reason,
  });
  Future<void> reviewCorrection(
    String workspaceId,
    String id, {
    required bool approve,
    String? note,
    DateTime? clockIn,
    DateTime? clockOut,
  });
  Future<void> recordAttendanceDay(
    String workspaceId, {
    required String employeeMembershipId,
    int? overtimeOverrideMinutes,
    String? attendanceId,
    String? assignmentId,
    String? extraAuthorizationId,
    String? shiftId,
    required String operationalDate,
    required String reasonKind,
    required DateTime clockIn,
    required DateTime clockOut,
    required String reason,
  });
  Future<void> requestMissedAttendance(
    String workspaceId, {
    String? assignmentId,
    String? extraAuthorizationId,
    String? shiftId,
    required String operationalDate,
    required String reasonKind,
    required DateTime clockIn,
    required DateTime clockOut,
    required String reason,
  });
  Future<WorkPage<TeamAnnouncement>> announcements(
    String workspaceId, {
    int page = 1,
    bool pendingOnly = false,
  });
  Future<void> publish(
    String workspaceId, {
    required String clientId,
    required String title,
    required String body,
    required bool acknowledgment,
  });
  Future<void> markAnnouncement(
    String workspaceId,
    String id, {
    bool acknowledge = false,
  });
  Future<List<AnnouncementReader>> readers(String workspaceId, String id);
  Future<List<AssignedTeamTask>> assignedTasks(
    String workspaceId, {
    String? status,
  }) async => const [];
  Future<void> createAssignedTask(
    String workspaceId, {
    required List<String> assigneeMembershipIds,
    required String title,
    String? description,
    String priority = 'MEDIUM',
    DateTime? dueAt,
  }) async {}
  Future<void> updateAssignedTaskStatus(
    String workspaceId,
    String taskId,
    String status,
  ) async {}
  Future<void> remindAssignedTask(String workspaceId, String taskId) async {}
  Future<void> deleteAssignedTask(String workspaceId, String taskId) async {}
}

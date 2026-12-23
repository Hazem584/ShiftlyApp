import 'package:dio/dio.dart';
import 'package:shiftly/core/network/short_ttl_cache.dart';
import 'package:shiftly/features/team_work/domain/team_work_models.dart';
import 'package:shiftly/features/team_work/domain/team_work_repository.dart';

import 'api_team_work_corrections.dart';
import 'api_team_work_queries.dart';

class ApiTeamWorkRepository
    with ApiTeamWorkCorrections
    implements TeamWorkRepository {
  ApiTeamWorkRepository(this._dio);
  final Dio _dio;
  final _tasksCache = ShortTtlCache<WorkPage<WorkTask>>(resource: 'team-work');
  String _base(String id) => teamWorkBasePath(id);
  @override
  Future<void> postWorkRequest(
    String path, [
    Map<String, Object?>? data,
  ]) async {
    await runTeamWorkRequest(() => _dio.post<Object?>(path, data: data));
    _tasksCache.clear();
  }

  @override
  Future<WorkPage<WorkTask>> tasks(String workspaceId) => _tasksCache
      .getOrFetch(workspaceId, () => fetchWorkTasks(_dio, workspaceId));
  @override
  Future<CorrectionRequest> correction(String workspaceId, String id) =>
      fetchCorrectionById(_dio, workspaceId, id);
  @override
  Future<WorkPage<CorrectionRequest>> corrections(
    String workspaceId, {
    int page = 1,
    String? status,
  }) => fetchCorrectionsPage(_dio, workspaceId, page: page, status: status);
  @override
  Future<List<AssignedTeamTask>> assignedTasks(
    String workspaceId, {
    String? status,
  }) => fetchAssignedTasks(_dio, workspaceId, status: status);
  @override
  Future<void> createAssignedTask(
    String workspaceId, {
    required List<String> assigneeMembershipIds,
    required String title,
    String? description,
    String priority = 'MEDIUM',
    DateTime? dueAt,
  }) => postWorkRequest('${_base(workspaceId)}/assigned-tasks', {
    'assigneeMembershipIds': assigneeMembershipIds,
    'title': title.trim(),
    if (description != null && description.trim().isNotEmpty)
      'description': description.trim(),
    'priority': priority,
    if (dueAt != null) 'dueAt': dueAt.toUtc().toIso8601String(),
  });
  @override
  Future<void> updateAssignedTaskStatus(
    String workspaceId,
    String taskId,
    String status,
  ) async {
    await runTeamWorkRequest(
      () => _dio.patch<Object?>(
        '${_base(workspaceId)}/assigned-tasks/$taskId',
        data: {'status': status},
      ),
    );
    _tasksCache.clear();
  }

  @override
  Future<void> remindAssignedTask(String workspaceId, String taskId) =>
      postWorkRequest('${_base(workspaceId)}/assigned-tasks/$taskId/remind');

  @override
  Future<void> deleteAssignedTask(String workspaceId, String taskId) async {
    await runTeamWorkRequest(
      () =>
          _dio.delete<Object?>('${_base(workspaceId)}/assigned-tasks/$taskId'),
    );
    _tasksCache.clear();
  }
}

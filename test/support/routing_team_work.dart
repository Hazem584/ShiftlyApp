import 'package:shiftly/features/team_work/domain/team_work_models.dart';
import 'package:shiftly/features/team_work/domain/team_work_repository.dart';

class RoutingTeamWork implements TeamWorkRepository {
  String kind = 'SHIFT';

  @override
  Future<WorkPage<WorkTask>> tasks(String workspaceId) async => WorkPage([
    WorkTask.fromJson({
      'id': 'task',
      'kind': kind,
      'name': 'Sam',
      'createdAt': '2026-10-11T08:00:00Z',
    }),
  ], 1);

  @override
  Future<WorkPage<CorrectionRequest>> corrections(
    String workspaceId, {
    int page = 1,
    String? status,
  }) async => const WorkPage([], 0);

  @override
  Future<WorkPage<TeamAnnouncement>> announcements(
    String workspaceId, {
    int page = 1,
    bool pendingOnly = false,
  }) async => const WorkPage([], 0);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

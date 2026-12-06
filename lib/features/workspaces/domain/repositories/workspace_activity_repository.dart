import 'package:shiftly/features/workspaces/domain/entities/workspace_activity_log.dart';

abstract interface class WorkspaceActivityRepository {
  Future<({List<WorkspaceActivityLog> items, bool hasNext})> list(
    String workspaceId, {
    String? category,
    int page = 1,
  });
}

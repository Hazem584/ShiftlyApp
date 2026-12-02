import 'package:shiftly/features/workspaces/domain/entities/workspace_models.dart';

abstract interface class WorkspaceJoinCodeRepository {
  Future<WorkspaceRecord> joinWorkspaceByCode(String code, {String? jobTitle});
  Future<String> rotateWorkspaceCode(String workspaceId);
}

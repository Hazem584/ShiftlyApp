import 'package:shiftly/core/error/api_result.dart';
import 'package:shiftly/core/models/employee.dart';

import 'organization_command.dart';
import 'organization_models.dart';

abstract interface class OrganizationRepository {
  Future<ApiResult<List<Employee>>> chatCandidates(
    String workspaceId,
    String groupId,
  );
  Future<ApiResult<void>> submit(
    String workspaceId,
    String memberId,
    OrganizationCommand command,
  );
  Future<ApiResult<List<OrganizationTemplate>>> templates(
    String workspaceId,
    String memberId,
  );
  Future<ApiResult<OrganizationSnapshot>> load(String workspaceId);
  Future<ApiResult<int>> save(
    String workspaceId,
    int revision,
    OrganizationConfiguration configuration,
  );
  Future<ApiResult<List<OrganizationEntry>>> entries(
    String workspaceId,
    String memberId,
    String section,
    int page,
  );
  Future<ApiResult<void>> review(
    String workspaceId,
    String section,
    String id,
    bool approve,
    String? reason,
  );
  Future<ApiResult<void>> createChat(
    String workspaceId,
    String name,
    String kind,
    String? departmentId,
    List<String> members,
    bool allHistory,
  );
}

typedef OrganizationEntry = ({
  String id,
  String section,
  String status,
  List<(String, String)> fields,
});

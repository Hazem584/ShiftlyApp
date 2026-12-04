import 'package:shiftly/features/departments/domain/department_models.dart';

abstract interface class DepartmentsRepository {
  Future<List<DepartmentModel>> listDepartments(String workspaceId);

  Future<DepartmentModel> createDepartment(
    String workspaceId, {
    required String name,
    String? description,
    String? leaderMembershipId,
  });

  Future<DepartmentModel> updateDepartment(
    String workspaceId,
    String departmentId, {
    String? name,
    String? description,
    String? leaderMembershipId,
    bool clearLeader = false,
  });

  Future<void> deleteDepartment(String workspaceId, String departmentId);

  Future<void> assignMembers(
    String workspaceId,
    String departmentId,
    List<String> membershipIds,
  );

  Future<WorkspaceRolePermissionsData> getRolePermissions(String workspaceId);

  Future<WorkspaceRolePermissionsData> updateRolePermissions(
    String workspaceId,
    Map<String, RolePermissionConfig> roles,
  );
}

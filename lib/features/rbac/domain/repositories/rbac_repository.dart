import '../entities/custom_role.dart';
import '../entities/evaluated_access.dart';
import '../entities/rbac_catalog.dart';
import '../entities/role_permission_entry.dart';

abstract interface class RbacRepository {
  Future<RbacCatalog> getCatalog(String workspaceId);

  Future<EvaluatedAccess> getMyAccess(String workspaceId);

  Future<List<CustomRole>> listRoles(String workspaceId);

  Future<List<CustomRole>> seedPresets(String workspaceId);

  Future<CustomRole> createRole(
    String workspaceId, {
    required String name,
    String? description,
    String? departmentId,
    int hierarchyLevel = 1,
    String color = '#6C5CE7',
    bool isDefault = false,
    required List<RolePermissionEntry> permissions,
  });

  Future<CustomRole> updateRole(
    String workspaceId,
    String roleId, {
    String? name,
    String? description,
    int? hierarchyLevel,
    String? color,
    bool? isDefault,
    List<RolePermissionEntry>? permissions,
  });

  Future<void> deleteRole(String workspaceId, String roleId);
}

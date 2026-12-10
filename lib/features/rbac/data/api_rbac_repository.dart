import 'package:shiftly/features/employees/data/api_workforce_base.dart';
import 'package:shiftly/features/employees/data/workforce_json_parser.dart';
import 'package:shiftly/features/rbac/domain/entities/custom_role.dart';
import 'package:shiftly/features/rbac/domain/entities/evaluated_access.dart';
import 'package:shiftly/features/rbac/domain/entities/rbac_catalog.dart';
import 'package:shiftly/features/rbac/domain/entities/role_permission_entry.dart';
import 'package:shiftly/features/rbac/domain/repositories/rbac_repository.dart';

class ApiRbacRepository extends ApiWorkforceBase implements RbacRepository {
  ApiRbacRepository(super.dio);

  @override
  Future<RbacCatalog> getCatalog(String workspaceId) => request(() async {
    final res = await dio.get<Object?>('/workspaces/$workspaceId/rbac/catalog');
    return RbacCatalog.fromJson(asJsonMap(res.data));
  });

  @override
  Future<EvaluatedAccess> getMyAccess(String workspaceId) => request(() async {
    final res = await dio.get<Object?>('/workspaces/$workspaceId/rbac/my-access');
    return EvaluatedAccess.fromJson(asJsonMap(res.data));
  });

  @override
  Future<List<CustomRole>> listRoles(String workspaceId) => request(() async {
    final res = await dio.get<Object?>('/workspaces/$workspaceId/rbac/roles');
    final list = res.data as List<Object?>? ?? const [];
    return list.whereType<Map<String, dynamic>>().map(CustomRole.fromJson).toList();
  });

  @override
  Future<List<CustomRole>> seedPresets(String workspaceId) => request(() async {
    final res = await dio.post<Object?>('/workspaces/$workspaceId/rbac/roles/seed-presets');
    final list = res.data as List<Object?>? ?? const [];
    return list.whereType<Map<String, dynamic>>().map(CustomRole.fromJson).toList();
  });

  @override
  Future<CustomRole> createRole(
    String workspaceId, {
    required String name,
    String? description,
    String? departmentId,
    int hierarchyLevel = 1,
    String color = '#6C5CE7',
    bool isDefault = false,
    required List<RolePermissionEntry> permissions,
  }) => request(() async {
    final res = await dio.post<Object?>(
      '/workspaces/$workspaceId/rbac/roles',
      data: {
        'name': name.trim(),
        if (description != null) 'description': description.trim(),
        'departmentId': ?departmentId,
        'hierarchyLevel': hierarchyLevel,
        'color': color,
        'isDefault': isDefault,
        'permissions': permissions.map((p) => p.toJson()).toList(),
      },
    );
    return CustomRole.fromJson(asJsonMap(res.data));
  });

  @override
  Future<CustomRole> updateRole(
    String workspaceId,
    String roleId, {
    String? name,
    String? description,
    int? hierarchyLevel,
    String? color,
    bool? isDefault,
    List<RolePermissionEntry>? permissions,
  }) => request(() async {
    final res = await dio.patch<Object?>(
      '/workspaces/$workspaceId/rbac/roles/$roleId',
      data: {
        if (name != null) 'name': name.trim(),
        if (description != null) 'description': description.trim(),
        'hierarchyLevel': ?hierarchyLevel,
        'color': ?color,
        'isDefault': ?isDefault,
        if (permissions != null)
          'permissions': permissions.map((p) => p.toJson()).toList(),
      },
    );
    return CustomRole.fromJson(asJsonMap(res.data));
  });

  @override
  Future<void> deleteRole(String workspaceId, String roleId) => request(
    () => dio.delete<Object?>('/workspaces/$workspaceId/rbac/roles/$roleId'),
  );
}

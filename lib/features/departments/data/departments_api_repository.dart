import 'package:shiftly/core/network/api_endpoints.dart';
import 'package:shiftly/features/departments/domain/department_models.dart';
import 'package:shiftly/features/departments/domain/departments_repository.dart';
import 'package:shiftly/features/employees/data/api_workforce_base.dart';
import 'package:shiftly/features/employees/data/workforce_json_parser.dart';

class DepartmentsApiRepository extends ApiWorkforceBase
    implements DepartmentsRepository {
  DepartmentsApiRepository(super.dio);

  @override
  Future<List<DepartmentModel>> listDepartments(String workspaceId) => request(() async {
    final res = await dio.get<Object?>(ApiEndpoints.departments(workspaceId));
    final raw = res.data is Map ? asJsonMap(res.data)['data'] : res.data;
    return asJsonList(raw).map((e) => DepartmentModel.fromJson(asJsonMap(e))).toList(growable: false);
  });

  @override
  Future<DepartmentModel> createDepartment(
    String workspaceId, {
    required String name,
    String? description,
    String? leaderMembershipId,
  }) => request(() async {
    final trimmedDesc = description?.trim();
    final res = await dio.post<Object?>(
      ApiEndpoints.departments(workspaceId),
      data: <String, Object?>{
        'name': name.trim(),
        if (trimmedDesc != null && trimmedDesc.isNotEmpty)
          'description': trimmedDesc,
        if (leaderMembershipId != null && leaderMembershipId.isNotEmpty)
          'leaderMembershipId': leaderMembershipId,
      },
    );
    return DepartmentModel.fromJson(asJsonMap(res.data));
  });

  @override
  Future<DepartmentModel> updateDepartment(
    String workspaceId,
    String departmentId, {
    String? name,
    String? description,
    String? leaderMembershipId,
    bool clearLeader = false,
  }) => request(() async {
    final res = await dio.patch<Object?>(
      ApiEndpoints.department(workspaceId, departmentId),
      data: <String, Object?>{
        'name': ?name?.trim(),
        'description': ?description?.trim(),
        if (clearLeader) 'leaderMembershipId': null else 'leaderMembershipId': ?leaderMembershipId,
      },
    );
    return DepartmentModel.fromJson(asJsonMap(res.data));
  });

  @override
  Future<void> deleteDepartment(String workspaceId, String departmentId) =>
      request(() => dio.delete<Object?>(ApiEndpoints.department(workspaceId, departmentId)));

  @override
  Future<void> assignMembers(
    String workspaceId,
    String departmentId,
    List<String> membershipIds,
  ) => request(() => dio.post<Object?>(
    ApiEndpoints.departmentMembers(workspaceId, departmentId),
    data: <String, Object?>{'membershipIds': membershipIds},
  ));

  @override
  Future<WorkspaceRolePermissionsData> getRolePermissions(String workspaceId) =>
      request(() async {
        final res = await dio.get<Object?>(
          ApiEndpoints.workspaceRolePermissions(workspaceId),
        );
        return WorkspaceRolePermissionsData.fromJson(asJsonMap(res.data));
      });

  @override
  Future<WorkspaceRolePermissionsData> updateRolePermissions(
    String workspaceId,
    Map<String, RolePermissionConfig> roles,
  ) => request(() async {
    final payload = <String, Object?>{
      for (final e in roles.entries)
        if (e.key != 'MANAGER') e.key: e.value.toJson(),
    };
    final res = await dio.patch<Object?>(
      ApiEndpoints.workspaceRolePermissions(workspaceId),
      data: <String, Object?>{'roles': payload},
    );
    return WorkspaceRolePermissionsData.fromJson(asJsonMap(res.data));
  });
}

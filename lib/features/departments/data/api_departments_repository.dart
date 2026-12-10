import 'package:shiftly/features/departments/domain/entities/department_analytics_item.dart';
import 'package:shiftly/features/departments/domain/entities/department_capability.dart';
import 'package:shiftly/features/departments/domain/entities/department_item.dart';
import 'package:shiftly/features/departments/domain/entities/department_member_assignment.dart';
import 'package:shiftly/features/departments/domain/entities/industry_template.dart';
import 'package:shiftly/features/departments/domain/repositories/departments_repository.dart';
import 'package:shiftly/features/employees/data/api_workforce_base.dart';
import 'package:shiftly/features/employees/data/workforce_json_parser.dart';

class ApiDepartmentsRepository extends ApiWorkforceBase implements DepartmentsRepository {
  ApiDepartmentsRepository(super.dio);

  @override
  Future<List<IndustryTemplate>> listTemplates(String workspaceId) => request(() async {
    final res = await dio.get<Object?>('/workspaces/$workspaceId/departments/templates');
    return (res.data as List<Object?>? ?? const []).whereType<Map<String, dynamic>>().map(IndustryTemplate.fromJson).toList();
  });

  @override
  Future<List<DepartmentItem>> listDepartments(String workspaceId) => request(() async {
    final res = await dio.get<Object?>('/workspaces/$workspaceId/departments');
    return (res.data as List<Object?>? ?? const []).whereType<Map<String, dynamic>>().map(DepartmentItem.fromJson).toList();
  });

  @override
  Future<DepartmentItem> getDepartment(String workspaceId, String departmentId) => request(() async {
    final res = await dio.get<Object?>('/workspaces/$workspaceId/departments/$departmentId');
    return DepartmentItem.fromJson(asJsonMap(res.data));
  });

  @override
  Future<List<DepartmentMemberAssignment>> listMemberDepartments(String workspaceId, String memberId) => request(() async {
    final res = await dio.get<Object?>('/workspaces/$workspaceId/departments/member/$memberId');
    return (res.data as List<Object?>? ?? const []).whereType<Map<String, dynamic>>().map(DepartmentMemberAssignment.fromJson).toList();
  });

  @override
  Future<List<DepartmentItem>> applyTemplate(String workspaceId, String templateKey) => request(() async {
    final res = await dio.post<Object?>('/workspaces/$workspaceId/departments/templates/apply', data: {'templateKey': templateKey});
    return (res.data as List<Object?>? ?? const []).whereType<Map<String, dynamic>>().map(DepartmentItem.fromJson).toList();
  });

  @override
  Future<DepartmentItem> createDepartment(
    String workspaceId, {
    required String name, String? code, String? description, String? parentId,
    bool restrictByCapabilities = false, bool inheritWorkspaceRules = true, List<DepartmentCapability>? capabilities,
  }) => request(() async {
    final res = await dio.post<Object?>('/workspaces/$workspaceId/departments', data: {
      'name': name.trim(), if (code != null && code.trim().isNotEmpty) 'code': code.trim(),
      if (description != null && description.trim().isNotEmpty) 'description': description.trim(),
      'parentId': ?parentId, 'restrictByCapabilities': restrictByCapabilities, 'inheritWorkspaceRules': inheritWorkspaceRules,
      if (capabilities != null) 'capabilities': capabilities.map((c) => c.toJson()).toList(),
    });
    return DepartmentItem.fromJson(asJsonMap(res.data));
  });

  @override
  Future<DepartmentItem> updateDepartment(
    String workspaceId, String departmentId, {
    String? name, String? code, String? description, String? parentId,
    bool? restrictByCapabilities, bool? inheritWorkspaceRules, List<DepartmentCapability>? capabilities,
  }) => request(() async {
    final res = await dio.patch<Object?>('/workspaces/$workspaceId/departments/$departmentId', data: {
      if (name != null) 'name': name.trim(), 'code': ?code, 'description': ?description, 'parentId': ?parentId,
      'restrictByCapabilities': ?restrictByCapabilities, 'inheritWorkspaceRules': ?inheritWorkspaceRules,
      if (capabilities != null) 'capabilities': capabilities.map((c) => c.toJson()).toList(),
    });
    return DepartmentItem.fromJson(asJsonMap(res.data));
  });

  @override
  Future<void> deleteDepartment(String workspaceId, String departmentId) =>
      request(() => dio.delete<Object?>('/workspaces/$workspaceId/departments/$departmentId'));
  @override
  Future<DepartmentMemberAssignment> assignMember(String workspaceId, String departmentId, {required String memberId, String? roleId, bool isPrimary = false}) =>
      request(() async {
        final res = await dio.post<Object?>('/workspaces/$workspaceId/departments/$departmentId/members', data: {'memberId': memberId, 'roleId': ?roleId, 'isPrimary': isPrimary});
        return DepartmentMemberAssignment.fromJson(asJsonMap(res.data));
      });
  @override
  Future<void> removeMember(String workspaceId, String departmentId, String memberId) =>
      request(() => dio.delete<Object?>('/workspaces/$workspaceId/departments/$departmentId/members/$memberId'));
  @override
  Future<List<DepartmentAnalyticsItem>> getAnalytics(String workspaceId, {int days = 30}) => request(() async {
    final res = await dio.get<Object?>('/workspaces/$workspaceId/departments/analytics/summary', queryParameters: {'days': days});
    final list = asJsonMap(res.data)['departments'] as List<Object?>? ?? const [];
    return list.whereType<Map<String, dynamic>>().map(DepartmentAnalyticsItem.fromJson).toList();
  });
  @override
  Future<String> syncChatChannel(String workspaceId, String departmentId) => request(() async {
    final res = await dio.post<Object?>('/workspaces/$workspaceId/departments/$departmentId/chat-channel');
    return asJsonMap(res.data)['name'] as String? ?? '';
  });
}

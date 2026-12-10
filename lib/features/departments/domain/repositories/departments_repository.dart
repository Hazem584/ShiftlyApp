import '../entities/department_analytics_item.dart';
import '../entities/department_capability.dart';
import '../entities/department_item.dart';
import '../entities/department_member_assignment.dart';
import '../entities/industry_template.dart';

abstract interface class DepartmentsRepository {
  Future<List<IndustryTemplate>> listTemplates(String workspaceId);
  Future<List<DepartmentItem>> listDepartments(String workspaceId);
  Future<DepartmentItem> getDepartment(String workspaceId, String departmentId);
  Future<List<DepartmentMemberAssignment>> listMemberDepartments(String workspaceId, String memberId);
  Future<List<DepartmentItem>> applyTemplate(String workspaceId, String templateKey);
  Future<DepartmentItem> createDepartment(
    String workspaceId, {
    required String name,
    String? code,
    String? description,
    String? parentId,
    bool restrictByCapabilities = false,
    bool inheritWorkspaceRules = true,
    List<DepartmentCapability>? capabilities,
  });
  Future<DepartmentItem> updateDepartment(
    String workspaceId,
    String departmentId, {
    String? name,
    String? code,
    String? description,
    String? parentId,
    bool? restrictByCapabilities,
    bool? inheritWorkspaceRules,
    List<DepartmentCapability>? capabilities,
  });
  Future<void> deleteDepartment(String workspaceId, String departmentId);
  Future<DepartmentMemberAssignment> assignMember(
    String workspaceId,
    String departmentId, {
    required String memberId,
    String? roleId,
    bool isPrimary = false,
  });
  Future<void> removeMember(String workspaceId, String departmentId, String memberId);
  Future<List<DepartmentAnalyticsItem>> getAnalytics(String workspaceId, {int days = 30});
  Future<String> syncChatChannel(String workspaceId, String departmentId);
}

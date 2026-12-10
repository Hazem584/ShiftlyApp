import 'department_capability.dart';
import 'department_member_assignment.dart';

class DepartmentItem {
  const DepartmentItem({
    required this.id,
    required this.workspaceId,
    required this.parentId,
    required this.name,
    required this.code,
    required this.description,
    required this.color,
    required this.icon,
    required this.managerMemberId,
    required this.managerName,
    required this.restrictByCapabilities,
    required this.inheritWorkspaceRules,
    required this.isActive,
    required this.memberCount,
    required this.childCount,
    required this.capabilities,
    required this.members,
  });

  final String id;
  final String workspaceId;
  final String? parentId;
  final String name;
  final String? code;
  final String? description;
  final String color;
  final String icon;
  final String? managerMemberId;
  final String? managerName;
  final bool restrictByCapabilities;
  final bool inheritWorkspaceRules;
  final bool isActive;
  final int memberCount;
  final int childCount;
  final List<DepartmentCapability> capabilities;
  final List<DepartmentMemberAssignment> members;

  factory DepartmentItem.fromJson(Map<String, dynamic> json) {
    final mgr = json['managerMember'] as Map<String, dynamic>?;
    final mgrProfile = mgr?['profile'] as Map<String, dynamic>?;
    final counts = json['_count'] as Map<String, dynamic>?;
    final rawCaps = json['capabilities'] as List<Object?>? ?? const [];
    final rawMembers = json['members'] as List<Object?>? ?? const [];
    return DepartmentItem(
      id: json['id'] as String? ?? '',
      workspaceId: json['workspaceId'] as String? ?? '',
      parentId: json['parentId'] as String?,
      name: json['name'] as String? ?? '',
      code: json['code'] as String?,
      description: json['description'] as String?,
      color: json['color'] as String? ?? '#6C5CE7',
      icon: json['icon'] as String? ?? 'apartment',
      managerMemberId: json['managerMemberId'] as String?,
      managerName: mgrProfile?['fullName'] as String?,
      restrictByCapabilities: json['restrictByCapabilities'] as bool? ?? false,
      inheritWorkspaceRules: json['inheritWorkspaceRules'] as bool? ?? true,
      isActive: json['isActive'] as bool? ?? true,
      memberCount: (counts?['members'] as num?)?.toInt() ?? rawMembers.length,
      childCount: (counts?['children'] as num?)?.toInt() ?? 0,
      capabilities: rawCaps.whereType<Map<String, dynamic>>().map(DepartmentCapability.fromJson).toList(),
      members: rawMembers.whereType<Map<String, dynamic>>().map(DepartmentMemberAssignment.fromJson).toList(),
    );
  }
}

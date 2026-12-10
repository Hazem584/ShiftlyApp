import 'role_permission_entry.dart';

class CustomRole {
  const CustomRole({
    required this.id,
    required this.workspaceId,
    required this.departmentId,
    required this.name,
    required this.slug,
    required this.description,
    required this.hierarchyLevel,
    required this.color,
    required this.isSystemPreset,
    required this.isDefault,
    required this.memberCount,
    required this.permissions,
  });

  final String id;
  final String workspaceId;
  final String? departmentId;
  final String name;
  final String slug;
  final String? description;
  final int hierarchyLevel;
  final String color;
  final bool isSystemPreset;
  final bool isDefault;
  final int memberCount;
  final List<RolePermissionEntry> permissions;

  factory CustomRole.fromJson(Map<String, dynamic> json) {
    final raw = json['permissions'] as List<Object?>? ?? const [];
    final countMap = json['_count'] as Map<String, dynamic>?;
    return CustomRole(
      id: json['id'] as String? ?? '',
      workspaceId: json['workspaceId'] as String? ?? '',
      departmentId: json['departmentId'] as String?,
      name: json['name'] as String? ?? '',
      slug: json['slug'] as String? ?? '',
      description: json['description'] as String?,
      hierarchyLevel: (json['hierarchyLevel'] as num?)?.toInt() ?? 1,
      color: json['color'] as String? ?? '#6C5CE7',
      isSystemPreset: json['isSystemPreset'] as bool? ?? false,
      isDefault: json['isDefault'] as bool? ?? false,
      memberCount: (countMap?['departmentRoles'] as num?)?.toInt() ?? 0,
      permissions: raw
          .whereType<Map<String, dynamic>>()
          .map(RolePermissionEntry.fromJson)
          .toList(),
    );
  }
}

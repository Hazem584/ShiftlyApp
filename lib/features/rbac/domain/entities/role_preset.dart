import 'role_permission_entry.dart';

class RolePreset {
  const RolePreset({
    required this.slug,
    required this.name,
    required this.description,
    required this.hierarchyLevel,
    required this.color,
    required this.isDefault,
    required this.permissions,
  });

  final String slug;
  final String name;
  final String description;
  final int hierarchyLevel;
  final String color;
  final bool isDefault;
  final List<RolePermissionEntry> permissions;

  factory RolePreset.fromJson(Map<String, dynamic> json) {
    final raw = json['permissions'] as List<Object?>? ?? const [];
    return RolePreset(
      slug: json['slug'] as String? ?? '',
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      hierarchyLevel: (json['hierarchyLevel'] as num?)?.toInt() ?? 1,
      color: json['color'] as String? ?? '#6C5CE7',
      isDefault: json['isDefault'] as bool? ?? false,
      permissions: raw
          .whereType<Map<String, dynamic>>()
          .map(RolePermissionEntry.fromJson)
          .toList(),
    );
  }
}

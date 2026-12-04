class RolePermissionConfig {
  const RolePermissionConfig({required this.scope, required this.permissions});

  final String scope;
  final Map<String, bool> permissions;

  RolePermissionConfig copyWith({
    String? scope,
    Map<String, bool>? permissions,
  }) => RolePermissionConfig(
    scope: scope ?? this.scope,
    permissions: permissions ?? this.permissions,
  );

  factory RolePermissionConfig.fromJson(Map<String, Object?> json) =>
      RolePermissionConfig(
        scope: (json['scope'] as String?) ?? 'SELF',
        permissions: parseBoolMap(json['permissions']),
      );

  Map<String, Object?> toJson() => <String, Object?>{
    'scope': scope,
    'permissions': permissions,
  };
}

class WorkspaceRolePermissionsData {
  const WorkspaceRolePermissionsData({
    required this.roles,
    required this.myRole,
    required this.myScope,
    required this.myPermissions,
  });

  final Map<String, RolePermissionConfig> roles;
  final String myRole;
  final String myScope;
  final Map<String, bool> myPermissions;

  factory WorkspaceRolePermissionsData.fromJson(Map<String, Object?> json) {
    final parsedRoles = <String, RolePermissionConfig>{};
    final rawRoles = json['roles'];
    if (rawRoles is Map) {
      for (final entry in rawRoles.entries) {
        if (entry.key is String && entry.value is Map) {
          parsedRoles[entry.key as String] = RolePermissionConfig.fromJson(
            Map<String, Object?>.from(entry.value as Map),
          );
        }
      }
    }
    return WorkspaceRolePermissionsData(
      roles: parsedRoles,
      myRole: (json['myRole'] as String?) ?? 'EMPLOYEE',
      myScope: (json['myScope'] as String?) ?? 'SELF',
      myPermissions: parseBoolMap(json['myPermissions']),
    );
  }
}

Map<String, bool> parseBoolMap(Object? raw) {
  final result = <String, bool>{};
  if (raw is Map) {
    for (final entry in raw.entries) {
      if (entry.key is String && entry.value is bool) {
        result[entry.key as String] = entry.value as bool;
      }
    }
  }
  return result;
}

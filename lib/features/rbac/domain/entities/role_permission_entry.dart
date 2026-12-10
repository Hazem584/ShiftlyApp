class RolePermissionEntry {
  const RolePermissionEntry({
    required this.permissionKey,
    required this.scope,
  });

  final String permissionKey;
  final String scope;

  RolePermissionEntry copyWith({String? permissionKey, String? scope}) {
    return RolePermissionEntry(
      permissionKey: permissionKey ?? this.permissionKey,
      scope: scope ?? this.scope,
    );
  }

  Map<String, dynamic> toJson() => {
    'permissionKey': permissionKey,
    'scope': scope,
  };

  factory RolePermissionEntry.fromJson(Map<String, dynamic> json) {
    return RolePermissionEntry(
      permissionKey: json['permissionKey'] as String? ?? '',
      scope: json['scope'] as String? ?? 'DEPARTMENT',
    );
  }
}

class PermissionDefinition {
  const PermissionDefinition({
    required this.key,
    required this.module,
    required this.label,
    required this.description,
    required this.defaultScope,
    required this.supportsDepartmentScope,
  });

  final String key;
  final String module;
  final String label;
  final String description;
  final String defaultScope;
  final bool supportsDepartmentScope;

  factory PermissionDefinition.fromJson(Map<String, dynamic> json) {
    return PermissionDefinition(
      key: json['key'] as String? ?? '',
      module: json['module'] as String? ?? 'other',
      label: json['label'] as String? ?? '',
      description: json['description'] as String? ?? '',
      defaultScope: json['defaultScope'] as String? ?? 'DEPARTMENT',
      supportsDepartmentScope: json['supportsDepartmentScope'] as bool? ?? true,
    );
  }
}

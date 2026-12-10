class EvaluatedDepartmentMembership {
  const EvaluatedDepartmentMembership({
    required this.departmentId,
    required this.name,
    required this.roleId,
    required this.roleName,
    required this.isPrimary,
  });

  final String departmentId;
  final String name;
  final String? roleId;
  final String? roleName;
  final bool isPrimary;

  factory EvaluatedDepartmentMembership.fromJson(Map<String, dynamic> json) {
    return EvaluatedDepartmentMembership(
      departmentId: json['departmentId'] as String? ?? '',
      name: json['name'] as String? ?? '',
      roleId: json['roleId'] as String?,
      roleName: json['roleName'] as String?,
      isPrimary: json['isPrimary'] as bool? ?? false,
    );
  }
}

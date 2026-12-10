class DepartmentMemberAssignment {
  const DepartmentMemberAssignment({
    required this.id,
    required this.departmentId,
    required this.departmentName,
    required this.memberId,
    required this.memberName,
    required this.memberJobTitle,
    required this.roleId,
    required this.roleName,
    required this.isPrimary,
  });

  final String id;
  final String departmentId;
  final String departmentName;
  final String memberId;
  final String memberName;
  final String? memberJobTitle;
  final String? roleId;
  final String? roleName;
  final bool isPrimary;

  factory DepartmentMemberAssignment.fromJson(Map<String, dynamic> json) {
    final dept = json['department'] as Map<String, dynamic>?;
    final member = json['member'] as Map<String, dynamic>?;
    final profile = member?['profile'] as Map<String, dynamic>?;
    final role = json['role'] as Map<String, dynamic>?;
    return DepartmentMemberAssignment(
      id: json['id'] as String? ?? '',
      departmentId: json['departmentId'] as String? ?? dept?['id'] as String? ?? '',
      departmentName: dept?['name'] as String? ?? '',
      memberId: json['memberId'] as String? ?? member?['id'] as String? ?? '',
      memberName: profile?['fullName'] as String? ?? profile?['email'] as String? ?? '',
      memberJobTitle: member?['jobTitle'] as String?,
      roleId: json['roleId'] as String? ?? role?['id'] as String?,
      roleName: role?['name'] as String?,
      isPrimary: json['isPrimary'] as bool? ?? false,
    );
  }
}

import 'evaluated_department_membership.dart';
import 'evaluated_permission.dart';

class EvaluatedAccess {
  const EvaluatedAccess({
    required this.isWorkspaceAdmin,
    required this.permissions,
    required this.departments,
  });

  final bool isWorkspaceAdmin;
  final Map<String, EvaluatedPermission> permissions;
  final List<EvaluatedDepartmentMembership> departments;

  const EvaluatedAccess.empty()
    : isWorkspaceAdmin = false,
      permissions = const {},
      departments = const [];

  const EvaluatedAccess.managerFallback()
    : isWorkspaceAdmin = true,
      permissions = const {},
      departments = const [];

  bool can(String key) => isWorkspaceAdmin || permissions.containsKey(key);

  String? scopeOf(String key) =>
      isWorkspaceAdmin ? 'WORKSPACE' : permissions[key]?.scope;

  factory EvaluatedAccess.fromJson(Map<String, dynamic> json) {
    final rawPerms = json['permissions'] as Map<String, dynamic>? ?? const {};
    final parsedPerms = <String, EvaluatedPermission>{};
    for (final entry in rawPerms.entries) {
      if (entry.value is Map<String, dynamic>) {
        parsedPerms[entry.key] = EvaluatedPermission.fromJson(
          entry.value as Map<String, dynamic>,
        );
      }
    }
    final rawDepts = json['departments'] as List<Object?>? ?? const [];
    return EvaluatedAccess(
      isWorkspaceAdmin: json['isWorkspaceAdmin'] as bool? ?? false,
      permissions: parsedPerms,
      departments: rawDepts
          .whereType<Map<String, dynamic>>()
          .map(EvaluatedDepartmentMembership.fromJson)
          .toList(),
    );
  }
}

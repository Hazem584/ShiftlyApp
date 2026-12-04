import 'package:shiftly/features/auth/domain/entities/current_user.dart';

class WorkspaceMembership {
  const WorkspaceMembership({
    required this.id,
    required this.role,
    required this.status,
    required this.workspace,
    this.jobTitle,
    this.joinedAt,
    this.departmentId,
    this.departmentName,
    this.myScope,
    this.myPermissions = const {},
  });

  final String id;
  final WorkspaceRole role;
  final MembershipStatus status;
  final String? jobTitle;
  final DateTime? joinedAt;
  final Workspace workspace;
  final String? departmentId;
  final String? departmentName;
  final String? myScope;
  final Map<String, bool> myPermissions;

  factory WorkspaceMembership.fromJson(Map<String, Object?> json) {
    final workspace = json['workspace'];
    if (workspace is! Map) throw const FormatException('Invalid workspace');
    final dept = json['department'];
    final rawPerms = json['myPermissions'];
    final parsedPerms = <String, bool>{};
    if (rawPerms is Map) {
      for (final entry in rawPerms.entries) {
        if (entry.key is String && entry.value is bool) {
          parsedPerms[entry.key as String] = entry.value as bool;
        }
      }
    }
    return WorkspaceMembership(
      id: currentUserRequiredString(json, 'id'),
      role: WorkspaceRole.parse(json['role']),
      status: MembershipStatus.parse(json['status']),
      jobTitle: currentUserOptionalString(json['jobTitle']),
      joinedAt: currentUserOptionalDate(json['joinedAt']),
      departmentId: currentUserOptionalString(json['departmentId']),
      departmentName: dept is Map
          ? currentUserOptionalString(dept['name'])
          : null,
      myScope: currentUserOptionalString(json['myScope']),
      myPermissions: Map<String, bool>.unmodifiable(parsedPerms),
      workspace: Workspace.fromJson(Map<String, Object?>.from(workspace)),
    );
  }
}

import 'package:equatable/equatable.dart';
import 'package:shiftly/core/session/workspace_role_defaults.dart';
import 'package:shiftly/features/auth/domain/entities/current_user.dart';

class FeatureSessionScope extends Equatable {
  const FeatureSessionScope({
    required this.userId,
    required this.workspaceId,
    required this.membershipId,
    required this.timezone,
    required this.role,
    this.workspaceName = '',
    this.membershipStatus = MembershipStatus.active,
    this.generation = 0,
    this.departmentId,
    this.departmentName,
    this.myScope,
    this.myPermissions = const {},
  });

  final String userId;
  final String workspaceId;
  final String membershipId;
  final String timezone;
  final WorkspaceRole role;
  final String workspaceName;
  final MembershipStatus membershipStatus;
  final int generation;
  final String? departmentId;
  final String? departmentName;
  final String? myScope;
  final Map<String, bool> myPermissions;

  bool get _isActive => membershipStatus == MembershipStatus.active;
  bool get isOwnerManager => role == WorkspaceRole.manager && _isActive;
  bool get isHr => role == WorkspaceRole.hr && _isActive;
  bool get isTeamLeader => role == WorkspaceRole.teamLeader && _isActive;
  bool get isManager => role.isLeadership && _isActive;
  bool get isEmployee => role == WorkspaceRole.employee && _isActive;
  bool get canClockInSelf => (isEmployee || isHr || isTeamLeader) && _isActive;

  bool hasPermission(String key) {
    if (!_isActive) return false;
    if (isOwnerManager) return true;
    return myPermissions[key] ?? defaultWorkspaceRolePermission(role, key);
  }

  bool get canManageAttendance => hasPermission('manage_attendance');
  bool get canManageShifts => hasPermission('manage_shifts');
  bool get canManageLeaves => hasPermission('manage_leaves');
  bool get canViewPayroll => hasPermission('view_payroll');
  bool get canManagePayroll => hasPermission('manage_payroll');
  bool get canManageEmployees => hasPermission('manage_employees');
  bool get canManageDepartments => hasPermission('manage_departments');
  bool get canManageLocations => hasPermission('manage_locations');
  bool get canManageTasksAnnouncements =>
      hasPermission('manage_tasks_announcements');
  bool get canCreateChatGroups => hasPermission('create_chat_groups');

  @override
  List<Object?> get props => [
    userId,
    workspaceId,
    membershipId,
    timezone,
    role,
    workspaceName,
    membershipStatus,
    generation,
    departmentId,
    departmentName,
    myScope,
    myPermissions,
  ];
}

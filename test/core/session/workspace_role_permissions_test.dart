import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/core/session/feature_scope.dart';
import 'package:shiftly/features/auth/domain/entities/current_user.dart';

void main() {
  group('WorkspaceRole & FeatureSessionScope permissions', () {
    test('parses HR and TEAM_LEADER roles with leadership flags', () {
      expect(WorkspaceRole.parse('MANAGER').isLeadership, isTrue);
      expect(WorkspaceRole.parse('HR'), WorkspaceRole.hr);
      expect(WorkspaceRole.parse('HR').isLeadership, isTrue);
      expect(WorkspaceRole.parse('TEAM_LEADER'), WorkspaceRole.teamLeader);
      expect(WorkspaceRole.parse('TEAM_LEADER').isLeadership, isTrue);
      expect(WorkspaceRole.parse('EMPLOYEE').isLeadership, isFalse);
      expect(WorkspaceRole.parse('OTHER'), WorkspaceRole.unknown);
    });

    test('parses department and dynamic permissions on WorkspaceMembership', () {
      final membership = WorkspaceMembership.fromJson(<String, Object?>{
        'id': 'm-1',
        'role': 'TEAM_LEADER',
        'status': 'ACTIVE',
        'departmentId': 'd-1',
        'department': <String, Object?>{'id': 'd-1', 'name': 'Inbound'},
        'myScope': 'DEPARTMENT',
        'myPermissions': <String, Object?>{
          'manage_attendance': true,
          'view_payroll': false,
          'create_chat_groups': true,
        },
        'workspace': <String, Object?>{
          'id': 'w-1',
          'name': 'Noon',
          'code': 'NOON01',
          'timezone': 'Africa/Cairo',
        },
      });

      expect(membership.role, WorkspaceRole.teamLeader);
      expect(membership.departmentId, 'd-1');
      expect(membership.departmentName, 'Inbound');
      expect(membership.myScope, 'DEPARTMENT');
      expect(membership.myPermissions['view_payroll'], isFalse);
      expect(membership.myPermissions['create_chat_groups'], isTrue);
    });

    test('enforces role-specific defaults and dynamic overrides on FeatureSessionScope', () {
      const managerScope = FeatureSessionScope(
        userId: 'u-1',
        workspaceId: 'w-1',
        membershipId: 'm-1',
        timezone: 'Africa/Cairo',
        role: WorkspaceRole.manager,
        myPermissions: {'view_payroll': false},
      );
      expect(managerScope.isOwnerManager, isTrue);
      expect(managerScope.isManager, isTrue);
      expect(managerScope.canViewPayroll, isTrue);
      expect(managerScope.canClockInSelf, isFalse);

      const leaderScope = FeatureSessionScope(
        userId: 'u-2',
        workspaceId: 'w-1',
        membershipId: 'm-2',
        timezone: 'Africa/Cairo',
        role: WorkspaceRole.teamLeader,
        departmentId: 'd-1',
        departmentName: 'Inbound',
        myScope: 'DEPARTMENT',
        myPermissions: {
          'manage_attendance': true,
          'view_payroll': false,
          'create_chat_groups': true,
        },
      );
      expect(leaderScope.isOwnerManager, isFalse);
      expect(leaderScope.isTeamLeader, isTrue);
      expect(leaderScope.isManager, isTrue);
      expect(leaderScope.canClockInSelf, isTrue);
      expect(leaderScope.canManageAttendance, isTrue);
      expect(leaderScope.canViewPayroll, isFalse);
      expect(leaderScope.canCreateChatGroups, isTrue);

      const hrScope = FeatureSessionScope(
        userId: 'u-3',
        workspaceId: 'w-1',
        membershipId: 'm-3',
        timezone: 'Africa/Cairo',
        role: WorkspaceRole.hr,
        myScope: 'ALL',
      );
      expect(hrScope.isHr, isTrue);
      expect(hrScope.canClockInSelf, isTrue);
      expect(hrScope.canViewPayroll, isTrue);
      expect(hrScope.canManageDepartments, isTrue);
    });
  });
}

abstract final class ApiEndpoints {
  static const bootstrap = '/auth/bootstrap';
  static const currentUser = '/auth/me';
  static const profile = '/profiles/me';
  static const avatar = '/profiles/me/avatar';
  static const workspaces = '/workspaces';
  static const joinWorkspaceByCode = '/workspaces/join';
  static String workspace(String workspaceId) => '/workspaces/$workspaceId';
  static String rotateWorkspaceCode(String workspaceId) =>
      '/workspaces/$workspaceId/code/rotate';
  static String employees(String workspaceId) =>
      '/workspaces/$workspaceId/employees';
  static String employee(String workspaceId, String membershipId) =>
      '/workspaces/$workspaceId/employees/$membershipId';
  static String workspaceInvitations(String workspaceId) =>
      '/workspaces/$workspaceId/invitations';
  static String departments(String workspaceId) =>
      '/workspaces/$workspaceId/departments';
  static String department(String workspaceId, String departmentId) =>
      '/workspaces/$workspaceId/departments/$departmentId';
  static String departmentMembers(String workspaceId, String departmentId) =>
      '/workspaces/$workspaceId/departments/$departmentId/members';
  static String workspaceRolePermissions(String workspaceId) =>
      '/workspaces/$workspaceId/role-permissions';
  static const myInvitations = '/invitations/me';
  static const acceptInvitation = '/invitations/accept';
}

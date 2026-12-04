class WorkspacePermissionMeta {
  const WorkspacePermissionMeta({
    required this.key,
    required this.title,
    required this.subtitle,
  });
  final String key;
  final String title;
  final String subtitle;
}

const List<WorkspacePermissionMeta> kWorkspacePermissionMeta = [
  WorkspacePermissionMeta(
    key: 'manage_attendance',
    title: 'Manage attendance',
    subtitle: 'View records and adjust check-in/out corrections',
  ),
  WorkspacePermissionMeta(
    key: 'manage_shifts',
    title: 'Manage shifts & schedules',
    subtitle: 'Create, edit, and assign work shifts',
  ),
  WorkspacePermissionMeta(
    key: 'manage_leaves',
    title: 'Manage leave requests',
    subtitle: 'Approve or reject employee leave requests',
  ),
  WorkspacePermissionMeta(
    key: 'view_payroll',
    title: 'View payroll & salaries',
    subtitle: 'See employee salaries, reports, and payroll entries',
  ),
  WorkspacePermissionMeta(
    key: 'manage_payroll',
    title: 'Manage payroll',
    subtitle: 'Create payroll entries, advances, and update policies',
  ),
  WorkspacePermissionMeta(
    key: 'manage_employees',
    title: 'Manage employees',
    subtitle: 'Invite, edit roles/departments, and update employee status',
  ),
  WorkspacePermissionMeta(
    key: 'manage_departments',
    title: 'Manage departments',
    subtitle: 'Create departments and assign team leaders & members',
  ),
  WorkspacePermissionMeta(
    key: 'manage_locations',
    title: 'Manage work locations',
    subtitle: 'Configure GPS geofences and workplace locations',
  ),
  WorkspacePermissionMeta(
    key: 'manage_tasks_announcements',
    title: 'Manage tasks & announcements',
    subtitle: 'Assign team tasks and publish announcements',
  ),
  WorkspacePermissionMeta(
    key: 'create_chat_groups',
    title: 'Create chat groups',
    subtitle: 'Create and manage team or department chat groups',
  ),
];

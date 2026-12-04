import 'package:shiftly/features/auth/domain/entities/current_user.dart';

bool defaultWorkspaceRolePermission(WorkspaceRole role, String key) =>
    switch (role) {
      WorkspaceRole.manager => true,
      WorkspaceRole.hr => switch (key) {
        'manage_attendance' ||
        'manage_shifts' ||
        'manage_leaves' ||
        'view_payroll' ||
        'manage_payroll' ||
        'manage_employees' ||
        'manage_departments' ||
        'manage_locations' ||
        'manage_tasks_announcements' ||
        'create_chat_groups' => true,
        _ => false,
      },
      WorkspaceRole.teamLeader => switch (key) {
        'manage_attendance' ||
        'manage_shifts' ||
        'manage_leaves' ||
        'manage_tasks_announcements' ||
        'create_chat_groups' => true,
        _ => false,
      },
      WorkspaceRole.employee || WorkspaceRole.unknown => false,
    };

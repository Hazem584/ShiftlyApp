import 'package:shiftly/features/auth/domain/entities/current_user.dart';

List<(String, String, String)> buildWorkHubDestinations(
  WorkspaceMembership? member,
  List<(String, String, String)> baseDestinations,
) {
  final isOwnerManager = member?.role == WorkspaceRole.manager;
  final isHrOrLeader =
      member?.role == WorkspaceRole.hr ||
      member?.role == WorkspaceRole.teamLeader;
  final canViewPayroll =
      member == null ||
      isOwnerManager ||
      (member.myPermissions['view_payroll'] ??
          (member.role == WorkspaceRole.hr));
  final canManageDepartments =
      isOwnerManager ||
      (member?.myPermissions['manage_departments'] ??
          (member?.role == WorkspaceRole.hr));
  return [
    for (final item in baseDestinations)
      if (item.$3 != 'reports' || canViewPayroll) item,
    if (isHrOrLeader)
      (
        'My attendance & shift',
        'Clock in/out, view your own shifts, leave & payslips',
        'my-attendance',
      ),
    if (canManageDepartments)
      (
        'Departments',
        'Manage company departments & team leaders',
        'departments',
      ),
    if (isOwnerManager)
      (
        'Roles & permissions',
        'Customize access rules for HR & Team Leaders',
        'permissions',
      ),
  ];
}

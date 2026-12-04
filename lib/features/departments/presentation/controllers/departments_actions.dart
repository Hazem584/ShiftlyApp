import 'package:flutter/material.dart';
import 'package:shiftly/core/error/api_error_parser.dart';
import 'package:shiftly/core/models/employee.dart';
import 'package:shiftly/core/services/toast_service.dart';
import 'package:shiftly/features/departments/domain/department_models.dart';
import 'package:shiftly/features/departments/domain/departments_repository.dart';
import 'package:shiftly/features/departments/presentation/dialogs/department_assign_members_sheet.dart';
import 'package:shiftly/features/departments/presentation/dialogs/department_delete_dialog.dart';
import 'package:shiftly/features/departments/presentation/dialogs/department_form_dialog.dart';

Future<bool> runSaveDepartmentAction(
  BuildContext context, {
  required DepartmentsRepository repo,
  required String workspaceId,
  required List<Employee> employees,
  DepartmentModel? existing,
}) async {
  final form = await showDepartmentFormDialog(
    context,
    existing: existing,
    employees: employees,
  );
  if (form == null || !context.mounted) return false;
  try {
    if (existing == null) {
      await repo.createDepartment(workspaceId, name: form.name, description: form.description, leaderMembershipId: form.leaderMembershipId);
    } else {
      await repo.updateDepartment(
        workspaceId, existing.id,
        name: form.name, description: form.description, leaderMembershipId: form.leaderMembershipId,
        clearLeader: form.leaderMembershipId == null && existing.leaderMembershipId != null,
      );
    }
    if (context.mounted) {
      ToastService.success(context, message: existing == null ? 'Department created.' : 'Department updated.');
    }
    return true;
  } catch (error) {
    if (context.mounted) ToastService.error(context, message: ApiErrorParser.parse(error).message);
    return false;
  }
}

Future<bool> runAssignMembersAction(
  BuildContext context, {
  required DepartmentsRepository repo, required String workspaceId,
  required DepartmentModel department, required List<Employee> employees,
}) async {
  final selected = await showDepartmentAssignMembersSheet(context, department: department, employees: employees);
  if (selected == null || !context.mounted) return false;
  try {
    await repo.assignMembers(workspaceId, department.id, selected);
    if (context.mounted) ToastService.success(context, message: 'Department members updated.');
    return true;
  } catch (error) {
    if (context.mounted) ToastService.error(context, message: ApiErrorParser.parse(error).message);
    return false;
  }
}

Future<bool> runDeleteDepartmentAction(
  BuildContext context, {
  required DepartmentsRepository repo, required String workspaceId, required DepartmentModel department,
}) async {
  final confirmed = await showDeleteDepartmentDialog(context);
  if (!confirmed || !context.mounted) return false;
  try {
    await repo.deleteDepartment(workspaceId, department.id);
    if (context.mounted) ToastService.success(context, message: 'Department deleted.');
    return true;
  } catch (error) {
    if (context.mounted) ToastService.error(context, message: ApiErrorParser.parse(error).message);
    return false;
  }
}

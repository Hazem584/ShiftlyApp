import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/error/api_error_parser.dart';
import 'package:shiftly/core/models/employee.dart';
import 'package:shiftly/core/services/toast_service.dart';
import 'package:shiftly/features/departments/domain/department_models.dart';
import 'package:shiftly/features/departments/domain/departments_repository.dart';
import 'package:shiftly/features/employees/domain/repositories/employee_repository.dart';
import 'package:shiftly/features/employees/presentation/cubit/employee_details_cubit.dart';
import 'package:shiftly/features/employees/presentation/cubit/employees_cubit.dart';
import 'package:shiftly/features/employees/presentation/dialogs/employee_role_department_dialog.dart';

Future<void> editEmployeeRoleAndDepartment(
  BuildContext context, {
  required Employee employee,
  required String workspaceId,
  required String membershipId,
  required bool isOwnerManager,
}) async {
  List<DepartmentModel> departments = const [];
  if (getIt.isRegistered<DepartmentsRepository>()) {
    try {
      departments = await getIt<DepartmentsRepository>().listDepartments(
        workspaceId,
      );
    } catch (_) {}
  }
  if (!context.mounted) return;
  final result = await showEmployeeRoleDepartmentDialog(
    context,
    employee: employee,
    departments: departments,
    isOwnerManager: isOwnerManager,
  );
  if (result == null || !context.mounted) return;
  try {
    await context.read<EmployeeRepository>().updateEmployeeRoleAndDepartment(
      workspaceId: workspaceId,
      membershipId: membershipId,
      role: result.role,
      departmentId: result.departmentId,
      updateDepartment: true,
    );
    if (!context.mounted) return;
    ToastService.success(
      context,
      message: 'Employee role & department updated.',
    );
    context.read<EmployeeDetailsCubit>().load(
      workspaceId: workspaceId,
      membershipId: membershipId,
      retain: true,
    );
    context.read<EmployeesCubit?>()?.load(refresh: true);
  } catch (error) {
    if (context.mounted) {
      ToastService.error(context, message: ApiErrorParser.parse(error).message);
    }
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/models/employee.dart';
import 'package:shiftly/core/services/toast_service.dart';
import 'package:shiftly/features/employees/presentation/cubit/employee_details_cubit.dart';
import 'package:shiftly/features/employees/presentation/dialogs/employee_compensation_dialog_state.dart';
import 'package:shiftly/features/reports/presentation/attendance_reports_cubit.dart';

Future<void> showEmployeeCompensationDialog(
  BuildContext context, {
  required String workspaceId,
  required String membershipId,
  required Employee employee,
}) async {
  final saved = await showDialog<bool>(
    context: context,
    builder: (_) => EmployeeCompensationDialog(
      workspaceId: workspaceId,
      membershipId: membershipId,
      employee: employee,
    ),
  );
  if (saved == true && context.mounted) {
    context.read<AttendanceReportsCubit?>()?.invalidate();
    await context.read<EmployeeDetailsCubit>().load(
      workspaceId: workspaceId,
      membershipId: membershipId,
      retain: true,
    );
    if (context.mounted) {
      ToastService.success(context, message: 'Compensation updated');
    }
  }
}

class EmployeeCompensationDialog extends StatefulWidget {
  const EmployeeCompensationDialog({
    super.key,
    required this.workspaceId,
    required this.membershipId,
    required this.employee,
  });

  final String workspaceId, membershipId;
  final Employee employee;

  @override
  State<EmployeeCompensationDialog> createState() =>
      EmployeeCompensationDialogState();
}

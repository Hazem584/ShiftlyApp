import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/employees/domain/repositories/employee_repository.dart';
import 'package:shiftly/features/employees/presentation/cubit/employee_details_cubit.dart';

Future<void> confirmResetTrustedDevice(
  BuildContext context, {
  required String workspaceId,
  required String membershipId,
  Future<void> Function()? onResetConfirmed,
}) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (dc) => AlertDialog(
      title: Text(dc.tr('Reset trusted device')),
      content: Text(
        dc.tr('Allow this employee to clock in from a new device?'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dc).pop(false),
          child: Text(dc.tr('Cancel')),
        ),
        FilledButton(
          key: const Key('confirm-reset-trusted-device'),
          onPressed: () => Navigator.of(dc).pop(true),
          child: Text(dc.tr('Reset')),
        ),
      ],
    ),
  );
  if (ok != true || !context.mounted) return;
  if (onResetConfirmed != null) return onResetConfirmed();
  await context.read<EmployeeRepository>().resetTrustedDevice(
    workspaceId: workspaceId,
    membershipId: membershipId,
  );
  if (!context.mounted) return;
  await context.read<EmployeeDetailsCubit>().load(
    workspaceId: workspaceId,
    membershipId: membershipId,
    retain: true,
  );
}

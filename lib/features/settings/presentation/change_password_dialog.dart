import 'package:flutter/material.dart';
import 'package:shiftly/core/services/toast_service.dart';
import 'package:shiftly/features/auth/domain/repositories/password_recovery_service.dart';
import 'package:shiftly/features/settings/presentation/change_password_dialog_state.dart';

Future<bool> showChangePasswordDialog(
  BuildContext context, {
  required PasswordRecoveryService service,
}) async {
  final updated = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => ChangePasswordDialog(service: service),
  );
  if (updated == true && context.mounted) {
    ToastService.success(context, message: 'Password updated successfully.');
  }
  return updated == true;
}

class ChangePasswordDialog extends StatefulWidget {
  const ChangePasswordDialog({required this.service, super.key});

  final PasswordRecoveryService service;

  @override
  State<ChangePasswordDialog> createState() => ChangePasswordDialogState();
}

import 'package:flutter/material.dart';
import 'package:shiftly/features/profile/domain/entities/account_deletion_preview.dart';
import 'package:shiftly/features/settings/presentation/delete_my_account_dialog_state.dart';

Future<bool> showDeleteMyAccountDialog(
  BuildContext context, {
  required AccountDeletionPreview preview,
  required Future<void> Function(String confirmation) onConfirm,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (_) =>
        DeleteMyAccountDialog(preview: preview, onConfirm: onConfirm),
  );
  return result == true;
}

class DeleteMyAccountDialog extends StatefulWidget {
  const DeleteMyAccountDialog({
    required this.preview,
    required this.onConfirm,
    super.key,
  });
  final AccountDeletionPreview preview;
  final Future<void> Function(String confirmation) onConfirm;

  @override
  State<DeleteMyAccountDialog> createState() => DeleteMyAccountDialogState();
}

import 'package:flutter/material.dart';
import 'package:shiftly/core/error/api_error_parser.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/profile/domain/entities/account_deletion_preview.dart';

Future<bool> showDeleteMyAccountDialog(
  BuildContext context, {
  required AccountDeletionPreview preview,
  required Future<void> Function(String confirmation) onConfirm,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => _DeleteMyAccountDialog(preview: preview, onConfirm: onConfirm),
  );
  return result == true;
}

class _DeleteMyAccountDialog extends StatefulWidget {
  const _DeleteMyAccountDialog({required this.preview, required this.onConfirm});
  final AccountDeletionPreview preview;
  final Future<void> Function(String confirmation) onConfirm;

  @override
  State<_DeleteMyAccountDialog> createState() => _DeleteMyAccountDialogState();
}

class _DeleteMyAccountDialogState extends State<_DeleteMyAccountDialog> {
  final _ctrl = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => (_busy = true, _error = null));
    try {
      await widget.onConfirm(_ctrl.text.trim());
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) setState(() => (_busy = false, _error = ApiErrorParser.parse(e).message));
    }
  }

  @override
  Widget build(BuildContext context) {
    final matches = _ctrl.text.trim() == widget.preview.confirmation;
    return AlertDialog(
      title: Text(context.tr('Delete account permanently?')),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(context.tr('This permanently removes your account, owned workspaces, and stored files.')),
          const SizedBox(height: 12),
          TextField(
            controller: _ctrl,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: context.tr('Type your email to confirm'),
              hintText: widget.preview.confirmation,
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.of(context).pop(false),
          child: Text(context.tr('Cancel')),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
          onPressed: _busy || !matches ? null : _submit,
          child: Text(context.tr('Delete permanently')),
        ),
      ],
    );
  }
}

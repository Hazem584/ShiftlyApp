import 'package:flutter/material.dart';
import 'package:shiftly/core/error/api_error_parser.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/settings/presentation/delete_my_account_dialog.dart';

class DeleteMyAccountDialogState extends State<DeleteMyAccountDialog> {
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
      await widget.onConfirm(widget.preview.confirmation);
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) {
        setState(
          () => (_busy = false, _error = ApiErrorParser.parse(e).message),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final matches =
        _ctrl.text.trim().toLowerCase() ==
        widget.preview.confirmation.toLowerCase();
    return AlertDialog(
      title: Text(context.tr('Delete account permanently?')),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.tr(
              'This permanently removes your account, owned workspaces, and stored files.',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _ctrl,
            keyboardType: TextInputType.emailAddress,
            textCapitalization: TextCapitalization.none,
            autocorrect: false,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: context.tr('Type your email to confirm'),
              hintText: widget.preview.confirmation,
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(
              context.tr(_error!),
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.of(context).pop(false),
          child: Text(context.tr('Cancel')),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
          onPressed: _busy || !matches ? null : _submit,
          child: Text(context.tr('Delete permanently')),
        ),
      ],
    );
  }
}

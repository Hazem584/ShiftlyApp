import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/widgets/busy_indicator.dart';
import 'package:shiftly/features/auth/domain/entities/authentication_exception.dart';
import 'package:shiftly/features/settings/presentation/change_password_dialog.dart';
import 'package:shiftly/features/settings/presentation/change_password_fields.dart';

class ChangePasswordDialogState extends State<ChangePasswordDialog> {
  final _formKey = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _confirm = TextEditingController();
  bool _obscureCurrent = true, _obscureNew = true, _obscureConfirm = true;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.service.changePassword(
        currentPassword: _current.text,
        newPassword: _next.text,
      );
      if (mounted) Navigator.of(context).pop(true);
    } on AuthenticationException catch (error) {
      if (mounted) setState(() => _error = error.failure.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(context.tr('Change password')),
    content: SingleChildScrollView(
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: buildChangePasswordFields(
            context,
            currentController: _current,
            newController: _next,
            confirmController: _confirm,
            obscureCurrent: _obscureCurrent,
            obscureNew: _obscureNew,
            obscureConfirm: _obscureConfirm,
            busy: _busy,
            errorMessage: _error,
            onToggleCurrent: () =>
                setState(() => _obscureCurrent = !_obscureCurrent),
            onToggleNew: () => setState(() => _obscureNew = !_obscureNew),
            onToggleConfirm: () =>
                setState(() => _obscureConfirm = !_obscureConfirm),
            onSubmit: _submit,
          ),
        ),
      ),
    ),
    actions: [
      TextButton(
        key: const Key('change-password-cancel'),
        onPressed: _busy ? null : () => Navigator.of(context).pop(false),
        child: Text(context.tr('Cancel')),
      ),
      FilledButton(
        key: const Key('change-password-submit'),
        onPressed: _busy ? null : _submit,
        child: _busy
            ? const SizedBox.square(dimension: 18, child: BusyIndicator())
            : Text(context.tr('Update password')),
      ),
    ],
  );
}

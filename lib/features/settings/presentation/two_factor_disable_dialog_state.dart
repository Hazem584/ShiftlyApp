import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/security/totp_code_field.dart';
import 'package:shiftly/core/security/totp_error_message.dart';
import 'package:shiftly/features/settings/presentation/two_factor_disable_dialog.dart';

class TwoFactorDisableDialogState extends State<TwoFactorDisableDialog> {
  final _codeCtrl = TextEditingController();
  final _focusNode = FocusNode();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _focusNode.dispose();
    _codeCtrl.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    if (_busy) return;
    final code = normalizeTotpDigits(_codeCtrl.text);
    if (code.length < 6) {
      setState(
        () => _error = context.tr(
          'Enter the 6-digit code from your authenticator app',
        ),
      );
      return;
    }
    setState(() => (_busy = true, _error = null));
    try {
      await widget.service.verifyTotp(factorId: widget.factorId, code: code);
      await widget.service.disableTotp(widget.factorId);
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      _codeCtrl.value = TextEditingValue.empty;
      _focusNode.unfocus();
      setState(() => _error = twoFactorErrorMessage(context, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(context.tr('Disable two-factor authentication')),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(context.tr('Enter the 6-digit code from your authenticator app')),
        const SizedBox(height: 12),
        buildTotpCodeField(
          context,
          controller: _codeCtrl,
          focusNode: _focusNode,
          autofocus: true,
          enabled: !_busy,
          error: _error,
          onChanged: (_) {
            if (_error != null) setState(() => _error = null);
          },
          onSubmitted: _confirm,
        ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: _busy ? null : () => Navigator.of(context).pop(false),
        child: Text(context.tr('Cancel')),
      ),
      FilledButton(
        onPressed: _busy ? null : _confirm,
        child: Text(context.tr('Disable')),
      ),
    ],
  );
}

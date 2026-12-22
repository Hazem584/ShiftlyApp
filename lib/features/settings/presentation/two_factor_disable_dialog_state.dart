import 'package:flutter/material.dart';
import 'package:shiftly/core/error/api_error_parser.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/settings/presentation/two_factor_disable_dialog.dart';

class TwoFactorDisableDialogState extends State<TwoFactorDisableDialog> {
  final _codeCtrl = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _codeCtrl.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    if (_busy) return;
    final code = _codeCtrl.text.trim();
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
      final parsed = ApiErrorParser.parse(e).message.trim();
      setState(
        () => _error = parsed.isNotEmpty
            ? parsed
            : context.tr('Invalid verification code. Please try again.'),
      );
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
        TextField(
          controller: _codeCtrl,
          keyboardType: TextInputType.number,
          maxLength: 6,
          autofocus: true,
          onChanged: (_) {
            if (_error != null) setState(() => _error = null);
          },
          onSubmitted: (_) => _confirm(),
          decoration: InputDecoration(
            labelText: context.tr('6-digit verification code'),
            errorText: _error,
          ),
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

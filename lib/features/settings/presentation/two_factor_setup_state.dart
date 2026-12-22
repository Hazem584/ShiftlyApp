import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/security/totp_code_field.dart';
import 'package:shiftly/core/security/totp_error_message.dart';
import 'package:shiftly/features/workspaces/presentation/widgets/workspace_qr_code.dart';

import 'totp_manual_key.dart';
import 'two_factor_setup_dialog.dart';

class TwoFactorSetupState extends State<TwoFactorSetupDialog> {
  final _code = TextEditingController();
  final _focusNode = FocusNode();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _focusNode.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    final code = normalizeTotpDigits(_code.text);
    if (_busy || !RegExp(r'^\d{6}$').hasMatch(code)) return;
    setState(() => (_busy = true, _error = null));
    try {
      await widget.service.verifyTotp(factorId: widget.factorId, code: code);
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      _code.value = TextEditingValue.empty;
      _focusNode.unfocus();
      setState(
        () => (_busy = false, _error = twoFactorErrorMessage(context, e)),
      );
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(context.tr('Enable two-factor authentication')),
    content: SizedBox(
      width: 360,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.tr(
                'Scan the QR code or add this secret key in Google Authenticator / Authy, then enter the 6-digit code:',
              ),
            ),
            if (widget.uri.isNotEmpty) ...[
              const SizedBox(height: 12),
              Center(
                child: WorkspaceQrCode(
                  key: const Key('totp-setup-qr'),
                  data: widget.uri,
                  size: 200,
                ),
              ),
            ],
            const SizedBox(height: 10),
            buildTotpManualKey(context, widget.secret),
            buildTotpCodeField(
              context,
              controller: _code,
              focusNode: _focusNode,
              enabled: !_busy,
              error: _error,
              onChanged: (_) => setState(() => _error = null),
              onSubmitted: _verify,
            ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: _busy ? null : () => Navigator.of(context).pop(false),
        child: Text(context.tr('Cancel')),
      ),
      FilledButton(
        onPressed: _busy || normalizeTotpDigits(_code.text).length < 6
            ? null
            : _verify,
        child: Text(context.tr('Verify & enable')),
      ),
    ],
  );
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shiftly/core/error/api_error_parser.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/security/totp_two_factor_service.dart';
import 'package:shiftly/core/services/toast_service.dart';
import 'package:shiftly/features/workspaces/presentation/widgets/workspace_qr_code.dart';

Future<bool> showTwoFactorSetupDialog(
  BuildContext context, {
  required TotpTwoFactorService service,
  required String factorId,
  required String secret,
  required String uri,
}) async {
  final res = await showDialog<bool>(
    context: context,
    builder: (_) => _TwoFactorSetupDialog(service: service, factorId: factorId, secret: secret, uri: uri),
  );
  return res == true;
}

class _TwoFactorSetupDialog extends StatefulWidget {
  const _TwoFactorSetupDialog({required this.service, required this.factorId, required this.secret, required this.uri});
  final TotpTwoFactorService service;
  final String factorId, secret, uri;
  @override
  State<_TwoFactorSetupDialog> createState() => _TwoFactorSetupDialogState();
}

class _TwoFactorSetupDialogState extends State<_TwoFactorSetupDialog> {
  final _code = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() { _code.dispose(); super.dispose(); }

  Future<void> _verify() async {
    final code = _code.text.trim();
    if (code.length < 6) return;
    setState(() => (_busy = true, _error = null));
    try {
      await widget.service.verifyTotp(factorId: widget.factorId, code: code);
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) setState(() => (_busy = false, _error = ApiErrorParser.parse(e).message));
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(context.tr('Enable two-factor authentication')),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(context.tr('Scan the QR code or add this secret key in Google Authenticator / Authy, then enter the 6-digit code:')),
          if (widget.uri.isNotEmpty) ...[
            const SizedBox(height: 12),
            Center(child: WorkspaceQrCode(data: widget.uri, size: 172)),
          ],
          const SizedBox(height: 10),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: SelectableText(widget.secret, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
            trailing: IconButton(
              icon: const Icon(Icons.copy_rounded),
              onPressed: () {
                Clipboard.setData(ClipboardData(text: widget.secret));
                ToastService.success(context, message: context.tr('Copied'));
              },
            ),
          ),
          TextField(
            controller: _code,
            keyboardType: TextInputType.number,
            maxLength: 6,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(labelText: context.tr('6-digit verification code')),
          ),
          if (_error != null) Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
        ],
      ),
    ),
    actions: [
      TextButton(onPressed: _busy ? null : () => Navigator.of(context).pop(false), child: Text(context.tr('Cancel'))),
      FilledButton(onPressed: _busy || _code.text.trim().length < 6 ? null : _verify, child: Text(context.tr('Verify & enable'))),
    ],
  );
}

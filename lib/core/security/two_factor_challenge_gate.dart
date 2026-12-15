import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shiftly/core/error/api_error_parser.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/security/totp_two_factor_service.dart';
import 'package:shiftly/core/services/toast_service.dart';
import 'package:shiftly/features/auth/domain/entities/auth_session.dart';
import 'package:shiftly/features/auth/domain/repositories/authentication_service.dart';

class TwoFactorChallengeGate extends StatefulWidget {
  const TwoFactorChallengeGate({required this.authentication, required this.service, required this.child, super.key});
  final AuthenticationService authentication;
  final TotpTwoFactorService service;
  final Widget child;
  @override
  State<TwoFactorChallengeGate> createState() => _TwoFactorChallengeGateState();
}

class _TwoFactorChallengeGateState extends State<TwoFactorChallengeGate> {
  final _codeCtrl = TextEditingController();
  late final StreamSubscription<AuthenticationEvent> _sub;
  bool _required = false, _busy = false;
  late bool _checking = widget.authentication.currentSession != null;

  @override
  void initState() {
    super.initState();
    _sub = widget.authentication.authStateChanges.listen((_) => _check());
    _check();
  }

  @override
  void dispose() { _sub.cancel(); _codeCtrl.dispose(); super.dispose(); }

  Future<void> _check() async {
    if (widget.authentication.currentSession == null) {
      if (mounted && (_required || _checking)) setState(() => (_required = false, _checking = false));
      return;
    }
    final needed = await widget.service.needsVerification();
    if (mounted && (needed != _required || _checking)) setState(() => (_required = needed, _checking = false));
  }

  Future<void> _verify() async {
    final code = _codeCtrl.text.trim();
    if (_busy || code.length < 6) return;
    setState(() => _busy = true);
    try {
      final factors = await widget.service.listVerifiedFactors();
      if (factors.isEmpty) { if (mounted) setState(() => _required = false); return; }
      await widget.service.verifyTotp(factorId: factors.first.id, code: code);
      _codeCtrl.clear();
      if (mounted) setState(() => _required = false);
    } catch (e) {
      if (mounted) ToastService.error(context, message: ApiErrorParser.parse(e).message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_checking) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (!_required) return widget.child;
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Icon(Icons.security_rounded, size: 56, color: Theme.of(context).colorScheme.primary),
                const SizedBox(height: 16),
                Text(context.tr('Two-factor verification'), textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 8),
                Text(context.tr('Enter the 6-digit code from your authenticator app'), textAlign: TextAlign.center),
                const SizedBox(height: 16),
                TextField(controller: _codeCtrl, keyboardType: TextInputType.number, maxLength: 6, textAlign: TextAlign.center, autofillHints: const [AutofillHints.oneTimeCode], onSubmitted: (_) => _verify(), decoration: InputDecoration(labelText: context.tr('6-digit verification code'))),
                const SizedBox(height: 12),
                FilledButton(onPressed: _busy ? null : _verify, child: Text(context.tr('Verify'))),
                TextButton(onPressed: _busy ? null : widget.authentication.signOut, child: Text(context.tr('Sign out'))),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

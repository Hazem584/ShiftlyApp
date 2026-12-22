import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/security/two_factor_challenge_gate.dart';
import 'package:shiftly/core/security/two_factor_challenge_view.dart';
import 'package:shiftly/core/session/session_coordinator.dart';
import 'package:shiftly/features/auth/domain/entities/auth_session.dart';

class TwoFactorChallengeGateState extends State<TwoFactorChallengeGate> {
  final _codeCtrl = TextEditingController();
  final _focusNode = FocusNode();
  late final StreamSubscription<AuthenticationEvent> _sub;
  bool _required = false, _busy = false;
  String? _error;
  late bool _checking = widget.authentication.currentSession != null;

  @override
  void initState() {
    super.initState();
    _sub = widget.authentication.authStateChanges.listen((_) => _check());
    _check();
  }

  @override
  void dispose() {
    _sub.cancel();
    _focusNode.dispose();
    _codeCtrl.dispose();
    super.dispose();
  }

  Future<void> _check() async {
    if (widget.authentication.currentSession == null) {
      _codeCtrl.value = TextEditingValue.empty;
      if (mounted && (_required || _checking)) {
        setState(() => (_required = false, _checking = false, _error = null));
      }
      return;
    }
    if (mounted && !_checking && !_required) setState(() => _checking = true);
    final needed = await widget.service.needsVerification();
    if (mounted && (needed != _required || _checking)) {
      setState(() => (_required = needed, _checking = false));
    }
  }

  Future<void> _verify() async {
    if (_busy) return;
    final code = normalizeTotpDigits(_codeCtrl.text);
    if (code.length < 6) {
      const msg = 'Enter the 6-digit code from your authenticator app';
      setState(() => _error = context.tr(msg));
      return;
    }
    setState(() => (_busy = true, _error = null));
    try {
      final factors = await widget.service.listVerifiedFactors();
      if (factors.isEmpty) throw StateError('No verified 2FA factor found.');
      await widget.service.verifyTotp(factorId: factors.first.id, code: code);
      _codeCtrl.value = TextEditingValue.empty;
      if (!mounted) return;
      final coordinator = context.read<SessionCoordinator?>();
      setState(() => (_required = false, _error = null));
      if (coordinator != null) unawaited(coordinator.retry());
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
  Widget build(BuildContext context) {
    if (_checking) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (!_required) return widget.child;
    return buildTwoFactorChallengeView(
      context,
      codeController: _codeCtrl,
      focusNode: _focusNode,
      busy: _busy,
      error: _error,
      onClearError: () {
        if (_error != null) setState(() => _error = null);
      },
      onVerify: _verify,
      onSignOut: () => signOutFromTwoFactorGate(context, widget.authentication),
    );
  }
}

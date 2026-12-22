import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/security/two_factor_challenge_gate.dart';
import 'package:shiftly/core/security/two_factor_challenge_view.dart';
import 'package:shiftly/core/services/toast_service.dart';
import 'package:shiftly/core/session/session_coordinator.dart';
import 'package:shiftly/features/auth/domain/entities/auth_session.dart';

class TwoFactorChallengeGateState extends State<TwoFactorChallengeGate> {
  final _codeCtrl = TextEditingController();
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
    _codeCtrl.dispose();
    super.dispose();
  }

  Future<void> _check() async {
    if (widget.authentication.currentSession == null) {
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

  Future<void> _signOut() =>
      signOutFromTwoFactorGate(context, widget.authentication);

  Future<void> _verify() async {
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
      final factors = await widget.service.listVerifiedFactors();
      if (factors.isNotEmpty) {
        await widget.service.verifyTotp(factorId: factors.first.id, code: code);
      }
      _codeCtrl.clear();
      if (!mounted) return;
      final coordinator = context.read<SessionCoordinator?>();
      setState(() => (_required = false, _error = null));
      if (coordinator != null) unawaited(coordinator.retry());
    } catch (e) {
      if (!mounted) return;
      final msg = twoFactorErrorMessage(context, e);
      setState(() => _error = msg);
      ToastService.error(context, message: msg);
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
      busy: _busy,
      error: _error,
      onClearError: () {
        if (_error != null) setState(() => _error = null);
      },
      onVerify: _verify,
      onSignOut: _signOut,
    );
  }
}

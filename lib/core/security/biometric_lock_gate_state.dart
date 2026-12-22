import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/security/biometric_lock_gate.dart';
import 'package:shiftly/core/security/biometric_lock_view.dart';

class BiometricLockGateState extends State<BiometricLockGate>
    with WidgetsBindingObserver {
  bool get _signedIn =>
      widget.authentication == null ||
      widget.authentication!.currentSession != null;
  late bool _locked = !kIsWeb && widget.service.isEnabled() && _signedIn;
  bool _obscured = false, _unsupported = false, _signingOut = false;
  DateTime? _pausedAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkInitialLock();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _checkInitialLock() async {
    if (kIsWeb || !widget.service.isEnabled() || !_signedIn) {
      if (mounted && (_locked || _unsupported || _obscured)) {
        setState(
          () => (_locked = false, _unsupported = false, _obscured = false),
        );
      }
      return;
    }
    final supported = await widget.service.isSupported();
    if (!mounted) return;
    setState(
      () => (_locked = true, _unsupported = !supported, _obscured = false),
    );
    if (supported) await _unlock();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (kIsWeb || !widget.service.isEnabled() || !_signedIn) return;
    if (state == AppLifecycleState.paused) _pausedAt = DateTime.now();
    if (state != AppLifecycleState.resumed) {
      if (mounted && !_obscured) setState(() => _obscured = true);
      return;
    }
    final relock = shouldRelockAfterPause(_pausedAt);
    _pausedAt = null;
    if (relock) {
      _checkInitialLock();
    } else if (mounted && _obscured) {
      setState(() => _obscured = false);
    }
  }

  Future<void> _unlock() async {
    final ok = await widget.service.authenticate(
      context.tr('Verify your identity to open Shiftly'),
    );
    if (ok && mounted) setState(() => (_locked = false, _obscured = false));
  }

  Future<void> _signOut() async {
    if (_signingOut) return;
    setState(() => _signingOut = true);
    try {
      await signOutFromBiometricLock(context, widget.authentication);
    } finally {
      if (mounted) {
        setState(
          () => (_signingOut = false, _locked = false, _obscured = false),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_locked && !_obscured) return widget.child;
    return buildBiometricLockView(
      context,
      obscuredOnly: _obscured && !_locked,
      unsupported: _unsupported,
      signingOut: _signingOut,
      showSignOut: widget.authentication != null,
      onUnlock: _unlock,
      onSignOut: _signOut,
    );
  }
}

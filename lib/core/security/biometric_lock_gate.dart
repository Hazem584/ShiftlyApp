import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/security/biometric_lock_service.dart';
import 'package:shiftly/features/auth/domain/repositories/authentication_service.dart';

class BiometricLockGate extends StatefulWidget {
  const BiometricLockGate({
    required this.service,
    required this.child,
    this.authentication,
    super.key,
  });

  final BiometricLockService service;
  final AuthenticationService? authentication;
  final Widget child;

  @override
  State<BiometricLockGate> createState() => _BiometricLockGateState();
}

class _BiometricLockGateState extends State<BiometricLockGate> with WidgetsBindingObserver {
  late bool _locked = !kIsWeb &&
      widget.service.isEnabled() &&
      (widget.authentication == null || widget.authentication!.currentSession != null);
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
    final signedIn = widget.authentication == null || widget.authentication!.currentSession != null;
    if (kIsWeb || !widget.service.isEnabled() || !signedIn || !await widget.service.isSupported()) {
      if (mounted && _locked) setState(() => _locked = false);
      return;
    }
    if (!mounted) return;
    setState(() => _locked = true);
    await _unlock();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      _pausedAt = DateTime.now();
    } else if (state == AppLifecycleState.resumed && _pausedAt != null) {
      final elapsed = DateTime.now().difference(_pausedAt!);
      _pausedAt = null;
      if (elapsed.inSeconds >= 30 && widget.service.isEnabled()) _checkInitialLock();
    }
  }

  Future<void> _unlock() async {
    final ok = await widget.service.authenticate(context.tr('Verify your identity to open Shiftly'));
    if (ok && mounted) setState(() => _locked = false);
  }

  @override
  Widget build(BuildContext context) {
    if (!_locked) return widget.child;
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.fingerprint_rounded, size: 64, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 16),
              Text(context.tr('Shiftly is locked'), style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              Text(context.tr('Use biometrics or device PIN to continue'), textAlign: TextAlign.center),
              const SizedBox(height: 20),
              FilledButton.icon(onPressed: _unlock, icon: const Icon(Icons.lock_open_rounded), label: Text(context.tr('Unlock'))),
              if (widget.authentication != null)
                TextButton(
                  onPressed: () {
                    setState(() => _locked = false);
                    widget.authentication!.signOut();
                  },
                  child: Text(context.tr('Sign out')),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

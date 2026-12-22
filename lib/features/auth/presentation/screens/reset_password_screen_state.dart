import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/services/toast_service.dart';
import 'package:shiftly/features/auth/domain/entities/authentication_exception.dart';
import 'package:shiftly/features/auth/domain/repositories/password_recovery_service.dart';
import 'package:shiftly/features/auth/presentation/screens/reset_password_screen.dart';
import 'package:shiftly/features/auth/presentation/widgets/reset_password_body.dart';

class ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _obscurePassword = true, _obscureConfirm = true, _loading = false;
  String? _error;

  PasswordRecoveryService? get _service =>
      widget.service ??
      (getIt.isRegistered<PasswordRecoveryService>()
          ? getIt<PasswordRecoveryService>()
          : null);

  Uri get _effectiveUri {
    final uri = widget.recoveryUri;
    if (kIsWeb &&
        uri.query.isEmpty &&
        uri.fragment.isEmpty &&
        Uri.base.path == '/reset-password' &&
        (Uri.base.hasQuery || Uri.base.fragment.isNotEmpty)) {
      return Uri.base;
    }
    return uri;
  }

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_loading || !(_formKey.currentState?.validate() ?? false)) return;
    final service = _service;
    if (service == null) {
      setState(() => _error = 'Authentication service is unavailable.');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await service.completeRecovery(
        recoveryUri: _effectiveUri,
        newPassword: _password.text,
      );
      if (!mounted) return;
      ToastService.success(
        context,
        message: 'Password updated. Sign in with your new password.',
      );
      context.go('/login');
    } on AuthenticationException catch (error) {
      if (!mounted) return;
      setState(() => _error = error.failure.message);
      ToastService.error(context, message: error.failure.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _leaveTo(String route) {
    final service = _service;
    if (service != null) unawaited(service.clearPendingRecoverySession());
    context.go(route);
  }

  @override
  Widget build(BuildContext context) => buildResetPasswordScaffold(
    context,
    formKey: _formKey,
    passwordController: _password,
    confirmController: _confirm,
    obscurePassword: _obscurePassword,
    obscureConfirm: _obscureConfirm,
    loading: _loading,
    errorMessage: _error,
    onTogglePassword: () =>
        setState(() => _obscurePassword = !_obscurePassword),
    onToggleConfirm: () => setState(() => _obscureConfirm = !_obscureConfirm),
    onSubmit: _submit,
    onRequestNew: () => _leaveTo('/forgot-password'),
    onBack: () => _leaveTo('/login'),
  );
}

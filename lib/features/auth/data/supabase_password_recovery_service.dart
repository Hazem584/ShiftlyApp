import 'dart:async';

import 'package:shiftly/core/config/app_config.dart';
import 'package:shiftly/features/auth/data/supabase_auth_mapper.dart';
import 'package:shiftly/features/auth/data/supabase_password_recovery_helpers.dart';
import 'package:shiftly/features/auth/data/supabase_password_verifier.dart';
import 'package:shiftly/features/auth/domain/repositories/password_recovery_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabasePasswordRecoveryService implements PasswordRecoveryService {
  SupabasePasswordRecoveryService(
    this._auth,
    this._config, {
    this._clearSession,
    this._verifyCurrentPassword,
  });

  final GoTrueClient _auth;
  final AppConfig _config;
  final Future<void> Function()? _clearSession;
  final CurrentPasswordVerifier? _verifyCurrentPassword;
  Uri? _exchangedUri;

  @override
  Future<void> sendResetEmail({required String email}) => runPasswordAuthCall(
    () => _auth.resetPasswordForEmail(
      email.trim().toLowerCase(),
      redirectTo: SupabaseAuthMapper.passwordResetRedirect,
    ),
    fallbackMessage:
        'Unable to send reset email. Check your connection and try again.',
  );

  @override
  Future<void> completeRecovery({
    required Uri recoveryUri,
    required String newPassword,
  }) async {
    validateNewPassword(newPassword);
    if (_exchangedUri != recoveryUri || _auth.currentSession == null) {
      if (!hasRecoveryCredentials(recoveryUri)) {
        throw authMessageException(invalidResetLinkMessage);
      }
      await runPasswordAuthCall(
        () => _auth.getSessionFromUrl(recoveryUri),
        fallbackMessage: invalidResetLinkMessage,
      );
      _exchangedUri = recoveryUri;
    }
    await updateAccountPassword(_auth, newPassword);
    _exchangedUri = null;
    await _runClearSession();
  }

  @override
  Future<void> clearPendingRecoverySession() async {
    if (_exchangedUri == null) return;
    _exchangedUri = null;
    await _runClearSession();
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    validateChangePasswordInput(currentPassword, newPassword);
    final email = _auth.currentUser?.email?.trim() ?? '';
    if (email.isEmpty) throw authMessageException(sessionExpiredMessage);
    final verifier = _verifyCurrentPassword;
    await (verifier != null
        ? verifier(email: email, password: currentPassword)
        : verifyCurrentPasswordWithSupabase(
            _config,
            email: email,
            password: currentPassword,
          ));
    await updateAccountPassword(_auth, newPassword);
  }

  Future<void> _runClearSession() async {
    try {
      final clear = _clearSession;
      await (clear != null
          ? clear()
          : _auth.signOut(scope: SignOutScope.local));
    } catch (_) {}
  }
}

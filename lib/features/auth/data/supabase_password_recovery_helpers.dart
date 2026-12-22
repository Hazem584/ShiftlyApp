import 'dart:async';

import 'package:shiftly/core/error/failure.dart';
import 'package:shiftly/features/auth/data/supabase_auth_failures.dart';
import 'package:shiftly/features/auth/domain/entities/authentication_exception.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const invalidResetLinkMessage =
    'This reset link is invalid or has expired. Request a new one.';
const updatePasswordFallbackMessage =
    'Unable to update your password. Check your connection and try again.';
const sessionExpiredMessage = 'Your session has expired. Please sign in again.';

bool hasRecoveryCredentials(Uri uri) =>
    uri.queryParameters.containsKey('code') ||
    uri.queryParameters.containsKey('error') ||
    uri.queryParameters.containsKey('error_code') ||
    uri.fragment.contains('access_token=') ||
    uri.fragment.contains('error=');

void validateNewPassword(String password) {
  if (password.length >= 8) return;
  throw const AuthenticationException(
    Failure(
      message: 'Choose a stronger password with at least 8 characters.',
      kind: FailureKind.validation,
    ),
  );
}

void validateChangePasswordInput(String currentPassword, String newPassword) {
  if (currentPassword.isEmpty) {
    throw const AuthenticationException(
      Failure(
        message: 'Current password is required.',
        kind: FailureKind.validation,
      ),
    );
  }
  validateNewPassword(newPassword);
  if (newPassword == currentPassword) {
    throw const AuthenticationException(
      Failure(
        message: 'New password must be different from your current password.',
        kind: FailureKind.validation,
      ),
    );
  }
}

Future<T> runPasswordAuthCall<T>(
  Future<T> Function() action, {
  required String fallbackMessage,
}) async {
  try {
    return await action().timeout(const Duration(seconds: 20));
  } on AuthenticationException {
    rethrow;
  } on TimeoutException {
    throw supabaseTimeoutException();
  } on AuthException catch (error) {
    throw AuthenticationException(mapSupabaseAuthFailure(error));
  } catch (_) {
    throw AuthenticationException(
      Failure(message: fallbackMessage, kind: FailureKind.network),
    );
  }
}

Future<void> updateAccountPassword(GoTrueClient auth, String newPassword) =>
    runPasswordAuthCall(
      () => auth.updateUser(UserAttributes(password: newPassword)),
      fallbackMessage: updatePasswordFallbackMessage,
    );

AuthenticationException authMessageException(
  String message, [
  FailureKind kind = FailureKind.authentication,
]) => AuthenticationException(Failure(message: message, kind: kind));

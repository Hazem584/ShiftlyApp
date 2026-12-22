import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/security/totp_code_field.dart';
import 'package:shiftly/core/session/session_coordinator.dart';
import 'package:shiftly/features/auth/domain/repositories/authentication_service.dart';

export 'package:shiftly/core/security/totp_error_message.dart';

Future<void> signOutFromTwoFactorGate(
  BuildContext context,
  AuthenticationService authentication,
) async {
  SessionCoordinator? coordinator;
  try {
    coordinator = context.read<SessionCoordinator?>();
  } catch (_) {}
  if (coordinator != null) {
    await coordinator.signOut();
  } else {
    await authentication.signOut();
  }
}

Widget buildTwoFactorChallengeView(
  BuildContext context, {
  required TextEditingController codeController,
  required FocusNode focusNode,
  required bool busy,
  required String? error,
  required VoidCallback onClearError,
  required VoidCallback onVerify,
  required VoidCallback onSignOut,
}) => Navigator(
  onDidRemovePage: (_) {},
  pages: [
    MaterialPage<void>(
      key: const ValueKey('two-factor-challenge-page'),
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 360),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Icon(
                      Icons.security_rounded,
                      size: 56,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      context.tr('Two-factor verification'),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      context.tr(
                        'Enter the 6-digit code from your authenticator app',
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    buildTotpCodeField(
                      context,
                      fieldKey: const Key('two-factor-code-field'),
                      controller: codeController,
                      focusNode: focusNode,
                      enabled: !busy,
                      error: error,
                      onChanged: (_) => onClearError(),
                      onSubmitted: onVerify,
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      key: const Key('two-factor-verify-button'),
                      onPressed: busy ? null : onVerify,
                      child: Text(context.tr('Verify')),
                    ),
                    TextButton(
                      key: const Key('two-factor-sign-out-button'),
                      onPressed: busy ? null : onSignOut,
                      child: Text(context.tr('Sign out')),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  ],
);

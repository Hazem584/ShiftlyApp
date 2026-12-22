import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/error/api_error_parser.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/session/session_coordinator.dart';
import 'package:shiftly/features/auth/domain/repositories/authentication_service.dart';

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

String twoFactorErrorMessage(BuildContext context, Object error) {
  final parsed = ApiErrorParser.parse(error).message.trim();
  return parsed.isNotEmpty
      ? parsed
      : context.tr('Invalid verification code. Please try again.');
}

Widget buildTwoFactorChallengeView(
  BuildContext context, {
  required TextEditingController codeController,
  required bool busy,
  required String? error,
  required VoidCallback onClearError,
  required VoidCallback onVerify,
  required VoidCallback onSignOut,
}) => Scaffold(
  body: Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 360),
      child: Padding(
        padding: const EdgeInsets.all(24),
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
              context.tr('Enter the 6-digit code from your authenticator app'),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: codeController,
              keyboardType: TextInputType.number,
              maxLength: 6,
              textAlign: TextAlign.center,
              autofillHints: const [AutofillHints.oneTimeCode],
              onChanged: (_) => onClearError(),
              onSubmitted: (_) => onVerify(),
              decoration: InputDecoration(
                labelText: context.tr('6-digit verification code'),
                errorText: error,
                errorMaxLines: 2,
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: busy ? null : onVerify,
              child: Text(context.tr('Verify')),
            ),
            TextButton(
              onPressed: busy ? null : onSignOut,
              child: Text(context.tr('Sign out')),
            ),
          ],
        ),
      ),
    ),
  ),
);

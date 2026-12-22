import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/session/session_coordinator.dart';
import 'package:shiftly/features/auth/domain/repositories/authentication_service.dart';

bool shouldRelockAfterPause(DateTime? pausedAt) =>
    pausedAt != null && DateTime.now().difference(pausedAt).inSeconds >= 5;

Future<void> signOutFromBiometricLock(
  BuildContext context,
  AuthenticationService? authentication,
) async {
  SessionCoordinator? coordinator;
  try {
    coordinator = context.read<SessionCoordinator?>();
  } catch (_) {}
  if (coordinator != null) {
    await coordinator.signOut();
  } else {
    await authentication?.signOut();
  }
}

Widget buildBiometricLockView(
  BuildContext context, {
  required bool obscuredOnly,
  required bool unsupported,
  required bool signingOut,
  required bool showSignOut,
  required VoidCallback onUnlock,
  required VoidCallback onSignOut,
}) => Scaffold(
  body: Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: obscuredOnly
          ? const Icon(Icons.lock_rounded, size: 56)
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.fingerprint_rounded,
                  size: 64,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: 16),
                Text(
                  context.tr('Shiftly is locked'),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  context.tr(
                    unsupported
                        ? 'Biometric verification unavailable. Sign out to continue.'
                        : 'Use biometrics or device PIN to continue',
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                if (!unsupported)
                  FilledButton.icon(
                    onPressed: onUnlock,
                    icon: const Icon(Icons.lock_open_rounded),
                    label: Text(context.tr('Unlock')),
                  ),
                if (showSignOut)
                  TextButton(
                    onPressed: signingOut ? null : onSignOut,
                    child: Text(context.tr('Sign out')),
                  ),
              ],
            ),
    ),
  ),
);

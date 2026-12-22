import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/security/totp_error_message.dart';
import 'package:shiftly/core/services/toast_service.dart';

void showTwoFactorError(BuildContext context, Object error) {
  ToastService.error(context, message: twoFactorErrorMessage(context, error));
}

Widget buildTwoFactorSwitch(
  BuildContext context,
  bool enabled,
  ValueChanged<bool>? onChanged,
) => Padding(
  padding: const EdgeInsets.only(top: 14),
  child: Card(
    child: SwitchListTile(
      key: const Key('two-factor-auth-switch'),
      secondary: const Icon(Icons.verified_user_outlined),
      title: Text(context.tr('Two-factor authentication (2FA)')),
      subtitle: Text(
        context.tr('Protect your account with an authenticator app'),
      ),
      value: enabled,
      onChanged: onChanged,
    ),
  ),
);

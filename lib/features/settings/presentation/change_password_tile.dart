import 'package:flutter/material.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/auth/domain/repositories/password_recovery_service.dart';
import 'package:shiftly/features/settings/presentation/change_password_dialog.dart';

class ChangePasswordTile extends StatelessWidget {
  const ChangePasswordTile({super.key});

  @override
  Widget build(BuildContext context) {
    if (!getIt.isRegistered<PasswordRecoveryService>()) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Card(
        child: ListTile(
          key: const Key('change-password-tile'),
          leading: const Icon(Icons.lock_reset_outlined),
          title: Text(context.tr('Change password')),
          subtitle: Text(context.tr('Update your account password')),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => showChangePasswordDialog(
            context,
            service: getIt<PasswordRecoveryService>(),
          ),
        ),
      ),
    );
  }
}

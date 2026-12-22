import 'package:flutter/material.dart';
import 'package:shiftly/core/security/totp_two_factor_service.dart';
import 'package:shiftly/features/settings/presentation/two_factor_disable_dialog_state.dart';

Future<bool> showTwoFactorDisableDialog(
  BuildContext context, {
  required TotpTwoFactorService service,
  required String factorId,
}) async {
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) =>
        TwoFactorDisableDialog(service: service, factorId: factorId),
  );
  return result == true;
}

class TwoFactorDisableDialog extends StatefulWidget {
  const TwoFactorDisableDialog({
    required this.service,
    required this.factorId,
    super.key,
  });

  final TotpTwoFactorService service;
  final String factorId;

  @override
  State<TwoFactorDisableDialog> createState() => TwoFactorDisableDialogState();
}

import 'package:flutter/material.dart';
import 'package:shiftly/core/security/totp_two_factor_service.dart';

import 'two_factor_setup_state.dart';

Future<bool> showTwoFactorSetupDialog(
  BuildContext context, {
  required TotpTwoFactorService service,
  required String factorId,
  required String secret,
  required String uri,
}) async {
  final res = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => TwoFactorSetupDialog(
      service: service,
      factorId: factorId,
      secret: secret,
      uri: uri,
    ),
  );
  return res == true;
}

class TwoFactorSetupDialog extends StatefulWidget {
  const TwoFactorSetupDialog({
    required this.service,
    required this.factorId,
    required this.secret,
    required this.uri,
    super.key,
  });
  final TotpTwoFactorService service;
  final String factorId, secret, uri;
  @override
  State<TwoFactorSetupDialog> createState() => TwoFactorSetupState();
}

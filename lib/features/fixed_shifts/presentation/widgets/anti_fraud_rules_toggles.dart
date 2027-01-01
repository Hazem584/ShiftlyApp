import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

Widget antiFraudRulesToggles({
  required BuildContext context,
  required String selfieMode,
  required bool deviceBindingEnabled,
  required bool selfieLivenessRequired,
  required bool disabled,
  required ValueChanged<bool> onDeviceBindingChanged,
  required ValueChanged<bool> onLivenessChanged,
}) {
  final livenessAvailable = selfieMode == 'REQUIRED';
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Divider(height: 24),
      SwitchListTile.adaptive(
        key: const Key('device-binding-toggle'),
        contentPadding: EdgeInsets.zero,
        title: Text(context.tr('Bind employee to one device')),
        subtitle: Text(
          context.tr('Block clock-in from another phone until you reset it'),
        ),
        value: deviceBindingEnabled,
        onChanged: disabled ? null : onDeviceBindingChanged,
      ),
      SwitchListTile.adaptive(
        key: const Key('selfie-liveness-toggle'),
        contentPadding: EdgeInsets.zero,
        title: Text(context.tr('Require live selfie check')),
        subtitle: Text(
          context.tr('Verify a live camera prompt during required selfies'),
        ),
        value: livenessAvailable && selfieLivenessRequired,
        onChanged: disabled || !livenessAvailable ? null : onLivenessChanged,
      ),
    ],
  );
}

import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/widgets/surface_card.dart';

import 'anti_fraud_rules_toggles.dart';
import 'attendance_rule_selector.dart';

Widget workLocationRules(
  BuildContext context,
  String mode,
  String selfieMode,
  bool disabled,
  ValueChanged<String> onModeChanged,
  ValueChanged<String> onSelfieModeChanged,
  VoidCallback onRefresh, {
  bool deviceBindingEnabled = false,
  bool selfieLivenessRequired = false,
  ValueChanged<bool>? onDeviceBindingChanged,
  ValueChanged<bool>? onLivenessChanged,
}) {
  final scheme = Theme.of(context).colorScheme;
  final theme = Theme.of(context);
  return SurfaceCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(Icons.verified_user_outlined, size: 20, color: scheme.primary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                context.tr('Attendance rules'),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            IconButton(
              tooltip: context.tr('Refresh'),
              onPressed: disabled ? null : onRefresh,
              icon: const Icon(Icons.refresh_rounded, size: 20),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          context.tr('Workplace location check'),
          style: theme.textTheme.labelLarge,
        ),
        const SizedBox(height: 8),
        attendanceRuleSelector(
          context,
          'geofence-mode',
          mode,
          const [('OFF', 'Off'), ('WARN', 'Warn'), ('ENFORCE', 'Enforce')],
          disabled,
          onModeChanged,
        ),
        const SizedBox(height: 16),
        Text(
          context.tr('Front-camera selfie at clock-in'),
          style: theme.textTheme.labelLarge,
        ),
        const SizedBox(height: 8),
        attendanceRuleSelector(
          context,
          'selfie-mode',
          selfieMode,
          const [
            ('OFF', 'Off'),
            ('OPTIONAL', 'Optional'),
            ('REQUIRED', 'Required'),
          ],
          disabled,
          onSelfieModeChanged,
        ),
        if (onDeviceBindingChanged != null && onLivenessChanged != null)
          antiFraudRulesToggles(
            context: context,
            selfieMode: selfieMode,
            deviceBindingEnabled: deviceBindingEnabled,
            selfieLivenessRequired: selfieLivenessRequired,
            disabled: disabled,
            onDeviceBindingChanged: onDeviceBindingChanged,
            onLivenessChanged: onLivenessChanged,
          ),
      ],
    ),
  );
}

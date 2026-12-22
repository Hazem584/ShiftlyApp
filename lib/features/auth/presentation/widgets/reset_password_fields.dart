import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/theme/app_palette.dart';
import 'package:shiftly/core/theme/app_theme.dart';
import 'package:shiftly/core/widgets/password_visibility_field.dart';

List<Widget> buildResetPasswordFields(
  BuildContext context, {
  required TextEditingController passwordController,
  required TextEditingController confirmController,
  required bool obscurePassword,
  required bool obscureConfirm,
  required bool loading,
  required String? errorMessage,
  required VoidCallback onTogglePassword,
  required VoidCallback onToggleConfirm,
  required VoidCallback onSubmit,
  required VoidCallback onRequestNew,
}) => [
  buildPasswordVisibilityField(
    context,
    fieldKey: const Key('reset-password'),
    controller: passwordController,
    label: 'New password',
    obscure: obscurePassword,
    enabled: !loading,
    onToggle: onTogglePassword,
    validator: (v) => (v ?? '').length < 8
        ? context.tr('Choose a stronger password with at least 8 characters.')
        : null,
  ),
  const SizedBox(height: AppSpacing.m),
  buildPasswordVisibilityField(
    context,
    fieldKey: const Key('reset-confirm-password'),
    controller: confirmController,
    label: 'Confirm new password',
    obscure: obscureConfirm,
    enabled: !loading,
    action: TextInputAction.done,
    onToggle: onToggleConfirm,
    onSubmitted: onSubmit,
    validator: (v) => v != passwordController.text
        ? context.tr('Passwords do not match.')
        : null,
  ),
  if (errorMessage != null) ...[
    const SizedBox(height: AppSpacing.m),
    Text(
      context.tr(errorMessage),
      key: const Key('reset-error'),
      textAlign: TextAlign.center,
      style: TextStyle(color: AppPalette.of(context).error),
    ),
    TextButton(
      key: const Key('reset-request-new'),
      onPressed: loading ? null : onRequestNew,
      child: Text(context.tr('Request a new reset link')),
    ),
  ],
];

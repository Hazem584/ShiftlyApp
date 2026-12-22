import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/theme/app_palette.dart';
import 'package:shiftly/core/theme/app_theme.dart';
import 'package:shiftly/core/widgets/password_visibility_field.dart';

List<Widget> buildChangePasswordFields(
  BuildContext context, {
  required TextEditingController currentController,
  required TextEditingController newController,
  required TextEditingController confirmController,
  required bool obscureCurrent,
  required bool obscureNew,
  required bool obscureConfirm,
  required bool busy,
  required String? errorMessage,
  required VoidCallback onToggleCurrent,
  required VoidCallback onToggleNew,
  required VoidCallback onToggleConfirm,
  required VoidCallback onSubmit,
}) => [
  buildPasswordVisibilityField(
    context,
    fieldKey: const Key('change-current-password'),
    controller: currentController,
    label: 'Current password',
    obscure: obscureCurrent,
    enabled: !busy,
    autofillHints: const [AutofillHints.password],
    onToggle: onToggleCurrent,
    validator: (v) => v == null || v.isEmpty
        ? context.tr('Current password is required.')
        : null,
  ),
  const SizedBox(height: AppSpacing.m),
  buildPasswordVisibilityField(
    context,
    fieldKey: const Key('change-new-password'),
    controller: newController,
    label: 'New password',
    obscure: obscureNew,
    enabled: !busy,
    onToggle: onToggleNew,
    validator: (v) {
      if ((v ?? '').length < 8) {
        return context.tr(
          'Choose a stronger password with at least 8 characters.',
        );
      }
      if (v == currentController.text) {
        return context.tr(
          'New password must be different from your current password.',
        );
      }
      return null;
    },
  ),
  const SizedBox(height: AppSpacing.m),
  buildPasswordVisibilityField(
    context,
    fieldKey: const Key('change-confirm-password'),
    controller: confirmController,
    label: 'Confirm new password',
    obscure: obscureConfirm,
    enabled: !busy,
    action: TextInputAction.done,
    onToggle: onToggleConfirm,
    onSubmitted: onSubmit,
    validator: (v) =>
        v != newController.text ? context.tr('Passwords do not match.') : null,
  ),
  if (errorMessage != null) ...[
    const SizedBox(height: AppSpacing.m),
    Text(
      context.tr(errorMessage),
      key: const Key('change-password-error'),
      style: TextStyle(color: AppPalette.of(context).error),
    ),
  ],
];

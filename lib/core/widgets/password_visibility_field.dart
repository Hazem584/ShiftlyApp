import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

Widget buildPasswordVisibilityField(
  BuildContext context, {
  required Key fieldKey,
  required TextEditingController controller,
  required String label,
  required bool obscure,
  required bool enabled,
  required VoidCallback onToggle,
  required String? Function(String?) validator,
  TextInputAction action = TextInputAction.next,
  Iterable<String> autofillHints = const [AutofillHints.newPassword],
  VoidCallback? onSubmitted,
}) => TextFormField(
  key: fieldKey,
  controller: controller,
  textDirection: TextDirection.ltr,
  enabled: enabled,
  obscureText: obscure,
  textInputAction: action,
  autofillHints: autofillHints,
  onFieldSubmitted: onSubmitted == null ? null : (_) => onSubmitted(),
  decoration: InputDecoration(
    labelText: context.tr(label),
    suffixIcon: IconButton(
      onPressed: enabled ? onToggle : null,
      icon: Icon(
        obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
      ),
    ),
  ),
  validator: validator,
);

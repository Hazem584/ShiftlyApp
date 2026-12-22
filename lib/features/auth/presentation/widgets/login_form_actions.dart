import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/localization/language_selector.dart';
import 'package:shiftly/core/theme/app_theme.dart';
import 'package:shiftly/core/theme/theme_selector.dart';
import 'package:shiftly/core/widgets/auth_submit_button.dart';
import 'package:shiftly/features/auth/presentation/widgets/auth_legal_notice.dart';

List<Widget> buildLoginFormActions(
  BuildContext context, {
  required bool loading,
  required String email,
  required VoidCallback onSubmit,
}) {
  final trimmedEmail = email.trim();
  final forgotRoute = Uri(
    path: '/forgot-password',
    queryParameters: trimmedEmail.isEmpty ? null : {'email': trimmedEmail},
  ).toString();
  return [
    const SizedBox(height: AppSpacing.s),
    Align(
      alignment: AlignmentDirectional.centerEnd,
      child: TextButton(
        key: const Key('login-forgot-password'),
        onPressed: loading ? null : () => context.go(forgotRoute),
        child: Text(context.tr('Forgot password?')),
      ),
    ),
    const SizedBox(height: AppSpacing.m),
    AuthSubmitButton(
      buttonKey: const Key('login-submit'),
      label: 'Sign in',
      loading: loading,
      onSubmit: onSubmit,
    ),
    const SizedBox(height: AppSpacing.s),
    TextButton(
      key: const Key('login-create-account'),
      onPressed: loading ? null : () => context.go('/register'),
      child: Text(context.tr('Don\u2019t have an account? Create account')),
    ),
    const SizedBox(height: AppSpacing.m),
    const AuthLegalNotice(),
    const SizedBox(height: 20),
    const Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [LanguageSelector(), ThemeSelector()],
    ),
  ];
}

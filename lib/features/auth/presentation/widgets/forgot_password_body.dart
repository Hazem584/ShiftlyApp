import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/localization/language_selector.dart';
import 'package:shiftly/core/theme/app_palette.dart';
import 'package:shiftly/core/theme/app_theme.dart';
import 'package:shiftly/core/theme/theme_selector.dart';
import 'package:shiftly/core/widgets/auth_brand_header.dart';
import 'package:shiftly/core/widgets/auth_submit_button.dart';

List<Widget> buildForgotPasswordBody(
  BuildContext context, {
  required TextEditingController emailController,
  required bool loading,
  required bool sent,
  required String? errorMessage,
  required VoidCallback onSubmit,
  required VoidCallback onBack,
}) => [
  AuthBrandHeader(
    showWordmark: true,
    title: context.tr(sent ? 'Check your inbox.' : 'Forgot password?'),
    subtitle: context.tr(
      sent
          ? 'We sent a password reset link if an account exists for that email.'
          : 'Enter your email and we’ll send you a link to reset your password.',
    ),
  ),
  const SizedBox(height: AppSpacing.xl),
  if (sent) ...[
    Card(
      key: const Key('forgot-sent-card'),
      child: ListTile(
        leading: const Icon(Icons.mark_email_read_outlined),
        title: Text(context.tr('Reset link sent')),
        subtitle: SelectableText(
          emailController.text.trim().toLowerCase(),
          textDirection: TextDirection.ltr,
        ),
      ),
    ),
    const SizedBox(height: AppSpacing.l),
    AuthSubmitButton(
      buttonKey: const Key('forgot-resend'),
      label: 'Resend reset link',
      loading: loading,
      onSubmit: onSubmit,
    ),
  ] else ...[
    TextFormField(
      key: const Key('forgot-email'),
      controller: emailController,
      textDirection: TextDirection.ltr,
      enabled: !loading,
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.done,
      autofillHints: const [AutofillHints.email],
      onFieldSubmitted: (_) => onSubmit(),
      decoration: InputDecoration(
        labelText: context.tr('Email'),
        hintText: context.tr('you@company.com'),
      ),
      validator: (v) =>
          RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v?.trim() ?? '')
          ? null
          : context.tr('Enter a valid email address'),
    ),
    if (errorMessage != null) ...[
      const SizedBox(height: AppSpacing.m),
      Text(
        context.tr(errorMessage),
        key: const Key('forgot-error'),
        textAlign: TextAlign.center,
        style: TextStyle(color: AppPalette.of(context).error),
      ),
    ],
    const SizedBox(height: AppSpacing.l),
    AuthSubmitButton(
      buttonKey: const Key('forgot-submit'),
      label: 'Send reset link',
      loading: loading,
      onSubmit: onSubmit,
    ),
  ],
  const SizedBox(height: AppSpacing.s),
  TextButton(
    key: const Key('forgot-back-to-login'),
    onPressed: loading ? null : onBack,
    child: Text(context.tr('Back to sign in')),
  ),
  const SizedBox(height: 20),
  const Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [LanguageSelector(), ThemeSelector()],
  ),
];

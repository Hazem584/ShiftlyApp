import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/localization/language_selector.dart';
import 'package:shiftly/core/theme/app_theme.dart';
import 'package:shiftly/core/theme/theme_selector.dart';
import 'package:shiftly/core/widgets/auth_brand_header.dart';
import 'package:shiftly/core/widgets/auth_page_layout.dart';
import 'package:shiftly/core/widgets/auth_submit_button.dart';
import 'package:shiftly/features/auth/presentation/widgets/reset_password_fields.dart';

Widget buildResetPasswordScaffold(
  BuildContext context, {
  required GlobalKey<FormState> formKey,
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
  required VoidCallback onBack,
}) => AuthPageLayout(
  child: Scaffold(
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.l),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Form(
              key: formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AuthBrandHeader(
                    showWordmark: true,
                    title: context.tr('Set a new password.'),
                    subtitle: context.tr(
                      'Choose a strong password with at least 8 characters.',
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  ...buildResetPasswordFields(
                    context,
                    passwordController: passwordController,
                    confirmController: confirmController,
                    obscurePassword: obscurePassword,
                    obscureConfirm: obscureConfirm,
                    loading: loading,
                    errorMessage: errorMessage,
                    onTogglePassword: onTogglePassword,
                    onToggleConfirm: onToggleConfirm,
                    onSubmit: onSubmit,
                    onRequestNew: onRequestNew,
                  ),
                  const SizedBox(height: AppSpacing.l),
                  AuthSubmitButton(
                    buttonKey: const Key('reset-submit'),
                    label: 'Update password',
                    loading: loading,
                    onSubmit: onSubmit,
                  ),
                  const SizedBox(height: AppSpacing.s),
                  TextButton(
                    key: const Key('reset-back-to-login'),
                    onPressed: loading ? null : onBack,
                    child: Text(context.tr('Back to sign in')),
                  ),
                  const SizedBox(height: 20),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [LanguageSelector(), ThemeSelector()],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  ),
);

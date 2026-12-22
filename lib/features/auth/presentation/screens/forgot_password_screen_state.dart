import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/services/toast_service.dart';
import 'package:shiftly/core/theme/app_theme.dart';
import 'package:shiftly/core/widgets/auth_page_layout.dart';
import 'package:shiftly/features/auth/domain/entities/authentication_exception.dart';
import 'package:shiftly/features/auth/domain/repositories/password_recovery_service.dart';
import 'package:shiftly/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:shiftly/features/auth/presentation/widgets/forgot_password_body.dart';

class ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _email;
  bool _loading = false;
  bool _sent = false;
  String? _error;

  PasswordRecoveryService? get _service =>
      widget.service ??
      (getIt.isRegistered<PasswordRecoveryService>()
          ? getIt<PasswordRecoveryService>()
          : null);

  @override
  void initState() {
    super.initState();
    _email = TextEditingController(text: widget.initialEmail?.trim() ?? '');
  }

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_loading) return;
    if (!_sent && !(_formKey.currentState?.validate() ?? false)) return;
    final service = _service;
    if (service == null) {
      setState(() => _error = 'Authentication service is unavailable.');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await service.sendResetEmail(email: _email.text);
      if (!mounted) return;
      setState(() => _sent = true);
      ToastService.success(context, message: 'Reset link sent.');
    } on AuthenticationException catch (error) {
      if (!mounted) return;
      setState(() => _error = error.failure.message);
      ToastService.error(context, message: error.failure.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => AuthPageLayout(
    child: Scaffold(
      body: SafeArea(
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.l),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: buildForgotPasswordBody(
                      context,
                      emailController: _email,
                      loading: _loading,
                      sent: _sent,
                      errorMessage: _error,
                      onSubmit: _submit,
                      onBack: () => context.go('/login'),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

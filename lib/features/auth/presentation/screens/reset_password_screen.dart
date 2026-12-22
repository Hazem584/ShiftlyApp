import 'package:flutter/material.dart';
import 'package:shiftly/features/auth/domain/repositories/password_recovery_service.dart';
import 'package:shiftly/features/auth/presentation/screens/reset_password_screen_state.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({
    required this.recoveryUri,
    this.service,
    super.key,
  });

  final Uri recoveryUri;
  final PasswordRecoveryService? service;

  @override
  State<ResetPasswordScreen> createState() => ResetPasswordScreenState();
}

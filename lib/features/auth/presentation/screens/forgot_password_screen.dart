import 'package:flutter/material.dart';
import 'package:shiftly/features/auth/domain/repositories/password_recovery_service.dart';
import 'package:shiftly/features/auth/presentation/screens/forgot_password_screen_state.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({this.initialEmail, this.service, super.key});

  final String? initialEmail;
  final PasswordRecoveryService? service;

  @override
  State<ForgotPasswordScreen> createState() => ForgotPasswordScreenState();
}

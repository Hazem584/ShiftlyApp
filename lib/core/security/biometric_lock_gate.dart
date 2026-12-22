import 'package:flutter/material.dart';
import 'package:shiftly/core/security/biometric_lock_gate_state.dart';
import 'package:shiftly/core/security/biometric_lock_service.dart';
import 'package:shiftly/features/auth/domain/repositories/authentication_service.dart';

class BiometricLockGate extends StatefulWidget {
  const BiometricLockGate({
    required this.service,
    required this.child,
    this.authentication,
    super.key,
  });

  final BiometricLockService service;
  final AuthenticationService? authentication;
  final Widget child;

  @override
  State<BiometricLockGate> createState() => BiometricLockGateState();
}

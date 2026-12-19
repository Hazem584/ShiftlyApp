import 'package:flutter/material.dart';
import 'package:shiftly/core/security/totp_two_factor_service.dart';
import 'package:shiftly/core/security/two_factor_challenge_gate_state.dart';
import 'package:shiftly/features/auth/domain/repositories/authentication_service.dart';

class TwoFactorChallengeGate extends StatefulWidget {
  const TwoFactorChallengeGate({
    required this.authentication,
    required this.service,
    required this.child,
    super.key,
  });
  final AuthenticationService authentication;
  final TotpTwoFactorService service;
  final Widget child;
  @override
  State<TwoFactorChallengeGate> createState() => TwoFactorChallengeGateState();
}

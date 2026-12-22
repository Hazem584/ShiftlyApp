import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:shiftly/core/monitoring/monitoring_gate_state.dart';
import 'package:shiftly/features/auth/domain/repositories/authentication_service.dart';

export 'package:shiftly/core/monitoring/release_policy.dart'
    show releaseChannel, validReleaseUrl;

class MonitoringGate extends StatefulWidget {
  const MonitoringGate({
    super.key,
    required this.apiClient,
    required this.authentication,
    required this.child,
    this.releaseClient,
    this.openRelease,
  });
  final Dio apiClient;
  final AuthenticationService authentication;
  final Widget child;
  final Dio? releaseClient;
  final Future<bool> Function(Uri)? openRelease;
  @override
  State<MonitoringGate> createState() => MonitoringGateState();
}

import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';

import 'platform_status_parser.dart';

Future<Map<String, dynamic>> loadPlatformStatus(Dio statusClient) =>
    fetchPlatformStatus(statusClient);

Future<void> checkPlatformAccess({
  required Dio apiClient,
  required bool hasSession,
  required void Function() onAllowed,
  required void Function(DioException error) onError,
}) async {
  if (!hasSession) return;
  try {
    await apiClient.get<Object?>('/platform/access');
    onAllowed();
  } on DioException catch (error) {
    onError(error);
  }
}

Timer startPlatformGateTimer(VoidCallback onTick) =>
    Timer.periodic(const Duration(minutes: 5), (_) {
      if (WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
        onTick();
      }
    });

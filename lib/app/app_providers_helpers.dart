import 'package:dio/dio.dart';
import 'package:shiftly/core/config/app_config.dart';

Dio createPlatformStatusClient(AppConfig config) => Dio(
  BaseOptions(
    baseUrl: config.apiBaseUrl.toString(),
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
  ),
);

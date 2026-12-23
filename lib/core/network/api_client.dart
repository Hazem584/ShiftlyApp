import 'package:dio/dio.dart';
import 'package:shiftly/core/config/app_config.dart';
import 'package:shiftly/core/error/api_error_parser.dart';
import 'package:shiftly/core/network/auth_interceptor.dart';
import 'package:shiftly/core/storage/active_workspace_storage.dart';
import 'package:shiftly/features/auth/domain/repositories/authentication_service.dart';

import 'get_retry_interceptor.dart';
import 'safe_network_interceptor.dart';
import 'shared_read_client.dart';

class ApiClient {
  ApiClient({
    required AppConfig config,
    required AuthenticationService authentication,
    required ActiveWorkspaceStorage workspaceStorage,
    Dio? dio,
    Interceptor? savedReads,
  }) : dio =
           dio ??
           SharedReadClient(
             () => authentication.currentSession?.accessToken,
             BaseOptions(
               baseUrl: config.apiBaseUrl.toString(),
               connectTimeout: const Duration(seconds: 20),
               sendTimeout: const Duration(seconds: 30),
               receiveTimeout: const Duration(seconds: 30),
               headers: const {
                 'Accept': 'application/json',
                 'Content-Type': 'application/json',
               },
             ),
           ) {
    this.dio.interceptors.addAll([
      AuthInterceptor(
        this.dio,
        authentication,
        workspaceStorage,
        config.apiBaseUrl,
      ),
      GetRetryInterceptor(this.dio),
      ?savedReads,
      SafeNetworkInterceptor(),
      InterceptorsWrapper(
        onError: (error, handler) => handler.reject(
          DioException(
            requestOptions: error.requestOptions,
            response: error.response,
            type: error.type,
            error: ApiErrorParser.parse(error),
            stackTrace: error.stackTrace,
            message: error.message,
          ),
        ),
      ),
    ]);
  }

  final Dio dio;
}

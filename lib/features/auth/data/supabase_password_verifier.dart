import 'package:dio/dio.dart';
import 'package:shiftly/core/config/app_config.dart';
import 'package:shiftly/core/error/failure.dart';
import 'package:shiftly/features/auth/domain/entities/authentication_exception.dart';

typedef CurrentPasswordVerifier = Future<void> Function({
  required String email,
  required String password,
});

Future<void> verifyCurrentPasswordWithSupabase(
  AppConfig config, {
  required String email,
  required String password,
}) async {
  final dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      validateStatus: (_) => true,
    ),
  );
  try {
    final tokenUrl = config.supabaseUrl.replace(
      path: '/auth/v1/token',
      queryParameters: const {'grant_type': 'password'},
    );
    final res = await dio.postUri<Object?>(
      tokenUrl,
      data: {'email': email, 'password': password},
      options: Options(
        headers: {
          'apikey': config.supabasePublishableKey,
          'Content-Type': 'application/json',
        },
      ),
    );
    final status = res.statusCode ?? 0;
    if (status == 200) {
      final token = res.data is Map ? (res.data as Map)['access_token'] : null;
      if (token is String && token.isNotEmpty) {
        await _revokeTempSession(dio, config, token);
      }
      return;
    }
    if (status == 400 || status == 401) {
      throw const AuthenticationException(
        Failure(
          message: 'Current password is incorrect.',
          kind: FailureKind.authentication,
        ),
      );
    }
    if (status == 429) {
      throw const AuthenticationException(
        Failure(message: 'Too many attempts. Please wait and try again.'),
      );
    }
    throw _verifyNetworkFailure();
  } on AuthenticationException {
    rethrow;
  } on DioException {
    throw _verifyNetworkFailure();
  } finally {
    dio.close(force: true);
  }
}

Future<void> _revokeTempSession(Dio dio, AppConfig cfg, String token) async {
  try {
    await dio.postUri<Object?>(
      cfg.supabaseUrl.replace(
        path: '/auth/v1/logout',
        queryParameters: const {'scope': 'local'},
      ),
      options: Options(
        headers: {
          'apikey': cfg.supabasePublishableKey,
          'Authorization': 'Bearer $token',
        },
      ),
    );
  } catch (_) {}
}

AuthenticationException _verifyNetworkFailure() =>
    const AuthenticationException(
      Failure(
        message: 'Unable to verify your current password. Check your connection and try again.',
        kind: FailureKind.network,
      ),
    );

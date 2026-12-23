import 'package:dio/dio.dart';

class GetRetryInterceptor extends Interceptor {
  GetRetryInterceptor(
    this._dio, {
    this.maxRetries = 2,
    this.baseDelay = const Duration(milliseconds: 300),
  });

  final Dio _dio;
  final int maxRetries;
  final Duration baseDelay;
  static const _retryKey = '_retryCount';
  static const _retryableStatuses = {502, 503, 504};

  bool _isTransient(DioException err) {
    if (err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.sendTimeout ||
        err.type == DioExceptionType.receiveTimeout) {
      return true;
    }
    return _retryableStatuses.contains(err.response?.statusCode);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    final attempt = (options.extra[_retryKey] as int?) ?? 0;
    final canRetry =
        options.method.toUpperCase() == 'GET' &&
        options.cancelToken?.isCancelled != true &&
        attempt < maxRetries &&
        _isTransient(err);
    if (!canRetry) return handler.next(err);

    options.extra[_retryKey] = attempt + 1;
    await Future<void>.delayed(baseDelay * (attempt + 1));
    if (options.cancelToken?.isCancelled == true) return handler.next(err);
    try {
      handler.resolve(await _dio.fetch<Object?>(options));
    } on DioException catch (nextErr) {
      handler.next(nextErr);
    }
  }
}

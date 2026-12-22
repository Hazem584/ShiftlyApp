import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:shiftly/features/auth/domain/entities/auth_session.dart';

import 'read_transport_io.dart'
    if (dart.library.js_interop) 'read_transport_browser.dart';
import 'shared_read_policy.dart';
import 'short_ttl_cache.dart';

class SharedReadClient extends ReadTransport {
  SharedReadClient(this._token, BaseOptions config)
    : _base = Uri.parse(config.baseUrl),
      super(config);

  final String? Function() _token;
  static final Type _jsonType = _typeOf<Object?>();
  static Type _typeOf<T>() => T;
  final Uri _base;
  int _revision = 0;
  final _pending =
      <(int, int, String, Uri, String, Type), Future<Response<dynamic>>>{};

  @override
  Future<Response<T>> fetch<T>(RequestOptions requestOptions) async {
    final request = requestOptions;
    if (const {'POST', 'PUT', 'PATCH', 'DELETE'}.contains(request.method)) {
      final workspaceWrite =
          request.path.startsWith('/workspaces/') ||
          request.path.startsWith('/attendance') ||
          request.path.startsWith('/leave-requests') ||
          request.path.startsWith('/personal-tasks');
      if (!workspaceWrite) return super.fetch<T>(request);
      _revision++;
      ShortTtlCache.invalidateWrite(request.path);
      try {
        return await super.fetch<T>(request);
      } finally {
        _revision++;
        ShortTtlCache.invalidateWrite(request.path);
      }
    }
    if ((T != _jsonType && T != dynamic) || !canShareRead(request, _base)) {
      return super.fetch<T>(request);
    }
    final token = _token();
    if (token == null || token.isEmpty) return super.fetch<T>(request);
    final key = (
      ShortTtlCache.sessionEpoch,
      _revision,
      token,
      request.uri,
      jsonEncode(request.headers, toEncodable: (v) => v.toString()),
      T,
    );
    final active = _pending[key];
    if (active != null) {
      final result = await active;
      final current = _token();
      if (key.$1 != ShortTtlCache.sessionEpoch ||
          current == null ||
          (token != current &&
              !AuthSession(accessToken: token)
                  .sameLoginAs(AuthSession(accessToken: current)))) {
        throw DioException(
          requestOptions: request,
          type: DioExceptionType.cancel,
        );
      }
      return Response<T>(
        requestOptions: request,
        data: copyReadData(result.data) as T?,
        headers: result.headers,
        statusCode: result.statusCode,
        statusMessage: result.statusMessage,
        isRedirect: result.isRedirect,
        redirects: result.redirects,
        extra: Map.of(result.extra),
      );
    }
    final future = super.fetch<T>(request);
    _pending[key] = future;
    try {
      return await future;
    } finally {
      _pending.remove(key);
    }
  }
}

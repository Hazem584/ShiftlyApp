import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/core/network/get_retry_interceptor.dart';

class _SequenceAdapter implements HttpClientAdapter {
  _SequenceAdapter(this.responses);
  final List<int> responses;
  int calls = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final code =
        responses[calls < responses.length ? calls : responses.length - 1];
    calls++;
    return ResponseBody.fromString(
      '{"ok":${code == 200}}',
      code,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  Dio buildDio(_SequenceAdapter adapter) =>
      Dio(BaseOptions(baseUrl: 'https://api.test'))
        ..httpClientAdapter = adapter
        ..interceptors.add(
          GetRetryInterceptor(
            Dio(BaseOptions(baseUrl: 'https://api.test'))
              ..httpClientAdapter = adapter,
            baseDelay: Duration.zero,
          ),
        );

  test('retries GET on 503 and succeeds on next attempt', () async {
    final adapter = _SequenceAdapter([503, 200]);
    final dio = buildDio(adapter);
    addTearDown(dio.close);

    final res = await dio.get<Object?>('/shifts');
    expect(res.statusCode, 200);
    expect(adapter.calls, 2);
  });

  test('does not retry POST on 503', () async {
    final adapter = _SequenceAdapter([503, 200]);
    final dio = buildDio(adapter);
    addTearDown(dio.close);

    await expectLater(
      dio.post<Object?>('/shifts'),
      throwsA(isA<DioException>()),
    );
    expect(adapter.calls, 1);
  });

  test('does not retry GET on 403', () async {
    final adapter = _SequenceAdapter([403, 200]);
    final dio = buildDio(adapter);
    addTearDown(dio.close);

    await expectLater(
      dio.get<Object?>('/shifts'),
      throwsA(isA<DioException>()),
    );
    expect(adapter.calls, 1);
  });
}

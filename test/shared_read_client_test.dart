import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/core/network/shared_read_client.dart';
import 'package:shiftly/core/network/short_ttl_cache.dart';

void main() {
  late SharedReadClient api;
  late Completer<void> gate;
  late String login;
  late int calls;
  late bool fail;
  setUp(() {
    calls = 0;
    fail = false;
    login = 'first';
    gate = Completer<void>();
    final config = BaseOptions(baseUrl: 'https://example.invalid/api/v1');
    api = SharedReadClient(() => login, config);
    api.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final id = ++calls;
          if (options.method == 'GET') await gate.future;
          if (fail) {
            handler.reject(DioException(requestOptions: options));
          } else {
            final response = Response(
              requestOptions: options,
              data: {'id': id},
            );
            handler.resolve(response);
          }
        },
      ),
    );
  });
  tearDown(() => api.close(force: true));
  const path = '/workspaces/a/dashboard';

  const team = '/workspaces/a/team-work/tasks';
  const myReads = ['/dashboard/me', '/attendance/me', '/personal-tasks'];
  for (final url in [path, ...myReads, team]) {
    test('joins concurrent reads only for $url', () async {
      final requests = List.generate(8, (_) => api.get<Object?>(url));
      gate.complete();
      final responses = await Future.wait(requests);
      expect(calls, 1);
      expect(responses.last.data, {'id': 1});
      expect(identical(responses.first.data, responses.last.data), isFalse);
      await api.get<Object?>(url);
      expect(calls, 2);
    });
  }
  test(
    'isolates workspace, filters, explicit refresh, recovery and cancellation',
    () async {
      final requests = [
        api.get(path),
        api.get('/workspaces/b/dashboard'),
        api.get(path, queryParameters: {'page': 2}),
        api.get(path, options: Options(extra: {'requireFresh': true})),
        api.get(path, cancelToken: CancelToken()),
        for (var i = 0; i < 2; i++) api.get('/attendance/me/current'),
        for (var i = 0; i < 2; i++)
          api.get(
            '/attendance/me',
            queryParameters: {'clientAttendanceId': 'id'},
          ),
      ];
      gate.complete();
      await Future.wait(requests);
      expect(calls, requests.length);
    },
  );
  test('writes and session changes separate subsequent loads', () async {
    final old = api.get(path);
    await api.patch('/workspaces/a/attendance/id');
    final after = api.get(path);
    login = 'second';
    final next = api.get(path);
    ShortTtlCache.clearAll();
    final changed = api.get(path);
    gate.complete();
    await Future.wait([old, after, next, changed]);
    expect(calls, 5);
  });
  test('failure releases the pending request for a retry', () async {
    fail = true;
    final result = Future.wait([api.get(path), api.get(path)]);
    gate.complete();
    await expectLater(result, throwsA(isA<DioException>()));
    expect(calls, 1);
    fail = false;
    await api.get(path);
    expect(calls, 2);
  });
}

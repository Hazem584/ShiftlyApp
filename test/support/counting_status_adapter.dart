import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

class CountingStatusAdapter implements HttpClientAdapter {
  CountingStatusAdapter(this.onFetch);
  final VoidCallback onFetch;
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? stream,
    Future<void>? cancel,
  ) async {
    onFetch();
    return ResponseBody.fromString(
      jsonEncode({'mode': 'OPERATIONAL', 'announcement': ''}),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
